--  Environment definition for synthesis.
--  Copyright (C) 2017 Tristan Gingold
--
--  This file is part of GHDL.
--
--  This program is free software: you can redistribute it and/or modify
--  it under the terms of the GNU General Public License as published by
--  the Free Software Foundation, either version 2 of the License, or
--  (at your option) any later version.
--
--  This program is distributed in the hope that it will be useful,
--  but WITHOUT ANY WARRANTY; without even the implied warranty of
--  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
--  GNU General Public License for more details.
--
--  You should have received a copy of the GNU General Public License
--  along with this program.  If not, see <gnu.org/licenses>.

with Name_Table;
with Errorout; use Errorout;

with Vhdl.Nodes; use Vhdl.Nodes;
with Vhdl.Errors; use Vhdl.Errors;
with Vhdl.Utils;

with Synth.Errors; use Synth.Errors;
with Synth.Vhdl_Context; use Synth.Vhdl_Context;

package body Synth.Vhdl_Environment is
   function Get_Bitwidth (Val : Memtyp) return Uns32 is
   begin
      return Val.Typ.W;
   end Get_Bitwidth;

   function Memtyp_To_Net (Ctxt : Builders.Context_Acc; Val : Memtyp)
                          return Net is
   begin
      return Get_Memtyp_Net (Ctxt, Val);
   end Memtyp_To_Net;

   function Partial_Memtyp_To_Net
     (Ctxt : Builders.Context_Acc; Val : Memtyp; Off : Uns32; Wd : Uns32)
     return Net is
   begin
      return Get_Partial_Memtyp_Net (Ctxt, Val, Off, Wd);
   end Partial_Memtyp_To_Net;

   procedure Warning_No_Assignment
     (Decl : Decl_Type; First_Off : Uns32; Last_Off : Uns32) is
   begin
      if Decl.Obj = Null_Iir then
         --  For interface view.  TODO: improve ?
         return;
      end if;

      if Last_Off < First_Off then
         Warning_Msg_Synth
           (Warnid_Nowrite, +Decl.Obj, "no assignment for %n", +Decl.Obj);
      elsif Last_Off = First_Off then
         Warning_Msg_Synth (+Decl.Obj, "no assignment for offset %v of %n",
                            (1 => +First_Off, 2 => +Decl.Obj));
      else
         Warning_Msg_Synth (+Decl.Obj, "no assignment for offsets %v:%v of %n",
                            (+First_Off, +Last_Off, +Decl.Obj));
      end if;
   end Warning_No_Assignment;

   function Info_Subrange_Vhdl (Off : Width; Wd : Width; Bnd: Bound_Type)
                               return String
   is
      function Image (V : Int32) return String
      is
         Res : constant String := Int32'Image (V);
      begin
         if V >= 0 then
            return Res (2 .. Res'Last);
         else
            return Res;
         end if;
      end Image;
   begin
      case Bnd.Dir is
         when Dir_To =>
            if Wd = 1 then
               return Image (Bnd.Right - Int32 (Off));
            else
               return Image (Bnd.Left + Int32 (Bnd.Len - (Off + Wd)))
                 & " to "
                 & Image (Bnd.Right - Int32 (Off));
            end if;
         when Dir_Downto =>
            if Wd = 1 then
               return Image (Bnd.Right + Int32 (Off));
            else
               return Image (Bnd.Left - Int32 (Bnd.Len - (Off + Wd)))
                 & " downto "
                 & Image (Bnd.Right + Int32 (Off));
            end if;
      end case;
   end Info_Subrange_Vhdl;

   procedure Info_Subnet_Vhdl (Loc    : Location_Type;
                               Prefix : String;
                               Otype  : Vhdl.Nodes.Node;
                               Typ    : Type_Acc;
                               Off    : Width;
                               Wd     : Width);

   --  Likewise, but for an array.  PREFIX ends with the open parenthesis and
   --  the indexes of the previous dimensions.
   procedure Info_Subnet_Array (Loc    : Location_Type;
                                Prefix : String;
                                Otype  : Vhdl.Nodes.Node;
                                Typ    : Type_Acc;
                                Off    : Width;
                                Wd     : Width)
   is
      El_Wd : constant Width := Typ.Arr_El.W;
      --  Indexes (from the right) of the first and last elements.
      First, Last : Uns32;

      --  Display bits SUB_OFF .. SUB_OFF + SUB_WD - 1 of element IDX.
      procedure Info_Element (Idx : Uns32; Sub_Off : Width; Sub_Wd : Width)
      is
         Name : constant String :=
           Prefix & Info_Subrange_Vhdl (Idx, 1, Typ.Abound);
      begin
         if not Typ.Alast then
            Info_Subnet_Array
              (Loc, Name & ", ", Otype, Typ.Arr_El, Sub_Off, Sub_Wd);
         elsif Sub_Wd = El_Wd then
            Info_Msg_Synth (+Loc, "  " & Name & ")");
         else
            Info_Subnet_Vhdl
              (Loc, Name & ")", Vhdl.Nodes.Get_Element_Subtype (Otype),
               Typ.Arr_El, Sub_Off, Sub_Wd);
         end if;
      end Info_Element;
   begin
      if El_Wd = 0 then
         return;
      end if;

      First := Off / El_Wd;
      Last := (Off + Wd - 1) / El_Wd;

      if First = Last then
         Info_Element (First, Off mod El_Wd, Wd);
         return;
      end if;

      --  The leftmost element (if partially covered).
      if (Off + Wd) mod El_Wd /= 0 then
         Info_Element (Last, 0, (Off + Wd) mod El_Wd);
         Last := Last - 1;
      end if;

      --  All the elements that are fully covered.
      if Off mod El_Wd /= 0 then
         First := First + 1;
      end if;
      if First <= Last then
         if Typ.Alast then
            Info_Msg_Synth
              (+Loc,
               "  " & Prefix
                 & Info_Subrange_Vhdl (First, Last - First + 1, Typ.Abound)
                 & ")");
         else
            for I in reverse First .. Last loop
               Info_Element (I, 0, El_Wd);
            end loop;
         end if;
      end if;

      --  The rightmost element (if partially covered).
      if Off mod El_Wd /= 0 then
         Info_Element (First - 1, Off mod El_Wd, El_Wd - Off mod El_Wd);
      end if;
   end Info_Subnet_Array;

   procedure Info_Subnet_Vhdl (Loc    : Location_Type;
                               Prefix : String;
                               Otype  : Vhdl.Nodes.Node;
                               Typ    : Type_Acc;
                               Off    : Width;
                               Wd     : Width) is
   begin
      case Typ.Kind is
         when Type_Vector =>
            pragma Assert (Wd <= Typ.W);
            pragma Assert (Off /= 0 or else Wd /= Typ.W);
            Info_Msg_Synth
              (+Loc,
               "  " & Prefix
                 & "(" & Info_Subrange_Vhdl (Off, Wd, Typ.Abound) & ")");
         when Type_Array =>
            Info_Subnet_Array (Loc, Prefix & "(", Otype, Typ, Off, Wd);
         when Type_Slice =>
            Info_Msg_Synth (+Loc, "  " & Prefix & "(??)");
         when Type_Record =>
            declare
               Els : constant Iir_Flist :=
                 Get_Elements_Declaration_List (Otype);
            begin
               for I in Typ.Rec.E'Range loop
                  declare
                     El : Rec_El_Type renames Typ.Rec.E (I);
                     Field : constant Vhdl.Nodes.Node :=
                       Get_Nth_Element (Els, Natural (I - 1));
                     Sub_Off : Uns32;
                     Sub_Wd : Width;
                  begin
                     if Off + Wd <= El.Offs.Net_Off then
                        --  Not covered anymore.
                        exit;
                     elsif Off >= El.Offs.Net_Off + El.Typ.W then
                        --  Not yet covered.
                        null;
                     elsif Off <= El.Offs.Net_Off
                       and then Off + Wd >= El.Offs.Net_Off + El.Typ.W
                     then
                        --  Fully covered.
                        Info_Msg_Synth
                          (+Loc,
                           "  " & Prefix & '.'
                             & Vhdl.Utils.Image_Identifier (Field));
                     else
                        --  Partially covered.
                        --  But shouldn't be part of a previous sub-element,
                        --  as the assignments should be distincts.
                        pragma Assert (Off >= El.Offs.Net_Off);
                        Sub_Off := Off - El.Offs.Net_Off;
                        Sub_Wd := El.Typ.W - (Off - El.Offs.Net_Off);
                        Sub_Wd := Width'Min (Sub_Wd, Wd);
                        Info_Subnet_Vhdl
                          (+Loc,
                           Prefix & '.' & Vhdl.Utils.Image_Identifier (Field),
                           Get_Type (Field), El.Typ, Sub_Off, Sub_Wd);
                     end if;
                  end;
               end loop;
            end;
         when others => raise Internal_Error;
      end case;
   end Info_Subnet_Vhdl;

   procedure Info_Subnet
     (Decl : Vhdl.Nodes.Node; Typ : Type_Acc; Off : Width; Wd : Width)
   is
      Loc : Location_Type;
   begin
      if Typ = null then
         --  Type is unknown, cannot display more infos.
         return;
      end if;

      if Off = 0 and Wd = Typ.W then
         --  Whole object, no need to give details.
         --  TODO: just say it ?
         return;
      end if;

      Loc := Vhdl.Nodes.Get_Location (Decl);
      Info_Msg_Synth (+Loc, " this concerns these parts of the signal:");
      Info_Subnet_Vhdl (Loc,
                        Name_Table.Image (Vhdl.Nodes.Get_Identifier (Decl)),
                        Vhdl.Nodes.Get_Type (Decl),
                        Typ, Off, Wd);
   end Info_Subnet;

   procedure Error_Multiple_Assignments
     (Decl : Decl_Type; First_Off : Uns32; Last_Off : Uns32) is
   begin
      Report_Start_Group;
      Error_Msg_Netlist
        (+Decl.Obj, "multiple assignments for %i offsets %v:%v",
         (+Decl.Obj, +First_Off, +Last_Off));
      Info_Subnet (Decl.Obj, Decl.Typ, First_Off, Last_Off + 1 - First_Off);
      Report_End_Group;
   end Error_Multiple_Assignments;

   --  Return True if ATYPE or a subelement of ATYPE is resolved.
   function Has_Resolution (Atype : Vhdl.Nodes.Node) return Boolean
   is
      use Vhdl.Nodes;
   begin
      if Get_Resolved_Flag (Atype) then
         return True;
      end if;
      case Get_Kind (Atype) is
         when Iir_Kinds_Array_Type_Definition =>
            return Has_Resolution (Get_Element_Subtype (Atype));
         when Iir_Kind_Record_Type_Definition
           | Iir_Kind_Record_Subtype_Definition =>
            declare
               Els : constant Iir_Flist :=
                 Get_Elements_Declaration_List (Atype);
            begin
               for I in Flist_First .. Flist_Last (Els) loop
                  if Has_Resolution (Get_Type (Get_Nth_Element (Els, I))) then
                     return True;
                  end if;
               end loop;
               return False;
            end;
         when others =>
            return False;
      end case;
   end Has_Resolution;

   function Is_Resolved (Decl : Decl_Type) return Boolean is
   begin
      return Has_Resolution (Vhdl.Nodes.Get_Type (Decl.Obj));
   end Is_Resolved;

   function Get_Location (Decl : Decl_Type) return Location_Type is
   begin
      return Get_Location (Decl.Obj);
   end Get_Location;
end Synth.Vhdl_Environment;
