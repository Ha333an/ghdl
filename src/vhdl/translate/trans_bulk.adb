--  EXPERIMENT (issue 3458): find the signals that can be a single object.
--
--  This program is free software: you can redistribute it and/or modify
--  it under the terms of the GNU General Public License as published by
--  the Free Software Foundation, either version 2 of the License, or
--  (at your option) any later version.

with Ada.Environment_Variables;
with Ada.Text_IO;
with Name_Table;
with Vhdl.Nodes_Meta; use Vhdl.Nodes_Meta;
with Vhdl.Nodes_Walk; use Vhdl.Nodes_Walk;
with Vhdl.Utils; use Vhdl.Utils;
with Vhdl.Sem_Names;

package body Trans_Bulk is
   --  The candidate, its driving process and the result of the walk.
   Sig : Iir;
   Driver : Iir;
   Bad : Boolean;
   Targeted : Boolean;

   procedure Visit (N : Iir; Read : Boolean; Proc : Iir);

   procedure Visit_Chain (Chain : Iir; Read : Boolean; Proc : Iir)
   is
      El : Iir := Chain;
   begin
      while El /= Null_Iir loop
         Visit (El, Read, Proc);
         El := Get_Chain (El);
      end loop;
   end Visit_Chain;

   --  Visit all the nodes owned by N.
   procedure Visit_Fields (N : Iir; Read : Boolean; Proc : Iir)
   is
      Fields : constant Fields_Array := Get_Fields (Get_Kind (N));
      F : Fields_Enum;
      Flist : Iir_Flist;
   begin
      for I in Fields'Range loop
         F := Fields (I);
         case Get_Field_Type (F) is
            when Type_Iir =>
               case Get_Field_Attribute (F) is
                  when Attr_None =>
                     Visit (Get_Iir (N, F), Read, Proc);
                  when Attr_Maybe_Ref =>
                     if not Get_Is_Ref (N) then
                        Visit (Get_Iir (N, F), Read, Proc);
                     end if;
                  when Attr_Chain =>
                     Visit_Chain (Get_Iir (N, F), Read, Proc);
                  when others =>
                     null;
               end case;
            when Type_Iir_Flist =>
               if Get_Field_Attribute (F) = Attr_None then
                  Flist := Get_Iir_Flist (N, F);
                  if Flist /= Null_Iir_Flist
                    and then Flist /= Iir_Flist_All
                    and then Flist /= Iir_Flist_Others
                  then
                     for J in Flist_First .. Flist_Last (Flist) loop
                        Visit (Get_Nth_Element (Flist, J), Read, Proc);
                     end loop;
                  end if;
               end if;
            when others =>
               null;
         end case;
      end loop;
   end Visit_Fields;

   function Check_Target (Target : Iir) return Walk_Status is
   begin
      if Get_Object_Prefix (Target) = Sig then
         Targeted := True;
      end if;
      return Walk_Continue;
   end Check_Target;

   --  A signal assignment.  Only the simple form without delay is allowed
   --  to assign the candidate.
   procedure Visit_Assignment (Stmt : Iir; Read : Boolean; Proc : Iir)
   is
      Target : constant Iir := Get_Target (Stmt);
      Status : Walk_Status;
      pragma Unreferenced (Status);
      We : Iir;
   begin
      Targeted := False;
      Status := Walk_Assignment_Target (Target, Check_Target'Access);
      if Targeted then
         if not Read
           or else Proc = Null_Iir
           or else (Get_Kind (Stmt)
                      /= Iir_Kind_Simple_Signal_Assignment_Statement)
           or else Get_Kind (Target) = Iir_Kind_Aggregate
           or else Get_Delay_Mechanism (Stmt) /= Iir_Inertial_Delay
           or else Get_Reject_Time_Expression (Stmt) /= Null_Iir
           or else (Driver /= Null_Iir and then Driver /= Proc)
           or else Get_Parent (Proc) /= Get_Parent (Sig)
         then
            Bad := True;
            return;
         end if;
         We := Get_Waveform_Chain (Stmt);
         if We = Null_Iir
           or else Get_Kind (We) /= Iir_Kind_Waveform_Element
           or else Get_Chain (We) /= Null_Iir
           or else Get_Time (We) /= Null_Iir
           or else Get_Kind (Get_We_Value (We)) = Iir_Kind_Null_Literal
         then
            Bad := True;
            return;
         end if;
         Driver := Proc;
      end if;
      Visit_Fields (Stmt, Read, Proc);
   end Visit_Assignment;

   --  True if the sensitivity list LIST may contain the candidate.
   function Is_In_Sensitivity (List : Iir_List) return Boolean
   is
      It : List_Iterator;
   begin
      if List = Iir_List_All then
         return True;
      end if;
      It := List_Iterate (List);
      while Is_Valid (It) loop
         if Get_Object_Prefix (Get_Element (It)) = Sig then
            return True;
         end if;
         Next (It);
      end loop;
      return False;
   end Is_In_Sensitivity;

   function Has_Signal_Parameter (Call : Iir) return Boolean
   is
      Inter : Iir;
   begin
      Inter := Get_Interface_Declaration_Chain (Get_Implementation (Call));
      while Inter /= Null_Iir loop
         if Get_Kind (Inter) = Iir_Kind_Interface_Signal_Declaration then
            return True;
         end if;
         Inter := Get_Chain (Inter);
      end loop;
      return False;
   end Has_Signal_Parameter;

   --  READ is true in the statements of a process, where reading the value of
   --  the candidate is allowed.  Any other reference to it is rejected.
   procedure Visit (N : Iir; Read : Boolean; Proc : Iir) is
   begin
      if Bad or N = Null_Iir then
         return;
      end if;

      case Get_Kind (N) is
         when Iir_Kind_Simple_Name
            | Iir_Kind_Selected_Name =>
            if Get_Named_Entity (N) = Sig then
               Bad := not Read;
            else
               Visit_Fields (N, Read, Proc);
            end if;
         when Iir_Kinds_Signal_Attribute
            | Iir_Kinds_Signal_Value_Attribute =>
            Visit_Fields (N, False, Proc);
         when Iir_Kind_Left_Array_Attribute
            | Iir_Kind_Right_Array_Attribute
            | Iir_Kind_High_Array_Attribute
            | Iir_Kind_Low_Array_Attribute
            | Iir_Kind_Length_Array_Attribute
            | Iir_Kind_Ascending_Array_Attribute
            | Iir_Kind_Range_Array_Attribute
            | Iir_Kind_Reverse_Range_Array_Attribute =>
            --  Only the bounds of the prefix are used.
            null;
         when Iir_Kind_Procedure_Call =>
            --  It could be associated to a signal parameter.
            Visit_Fields (N, False, Proc);
         when Iir_Kind_Function_Call =>
            Visit_Fields
              (N, Read and not Has_Signal_Parameter (N), Proc);
         when Iir_Kind_Wait_Statement =>
            declare
               List : constant Iir_List := Get_Sensitivity_List (N);
            begin
               if List /= Null_Iir_List and then Is_In_Sensitivity (List) then
                  Bad := True;
               end if;
            end;
            Visit_Fields (N, False, Proc);
         when Iir_Kind_Simple_Signal_Assignment_Statement
            | Iir_Kind_Conditional_Signal_Assignment_Statement
            | Iir_Kind_Selected_Waveform_Assignment_Statement
            | Iir_Kind_Signal_Force_Assignment_Statement
            | Iir_Kind_Signal_Release_Assignment_Statement =>
            Visit_Assignment (N, Read, Proc);
         when Iir_Kind_Psl_Assert_Directive
            | Iir_Kind_Psl_Assume_Directive
            | Iir_Kind_Psl_Cover_Directive
            | Iir_Kind_Psl_Restrict_Directive
            | Iir_Kind_Psl_Endpoint_Declaration
            | Iir_Kind_Psl_Declaration
            | Iir_Kind_Psl_Default_Clock =>
            --  The expressions of PSL are not walked.
            Bad := True;
         when Iir_Kind_Sensitized_Process_Statement =>
            if Is_In_Sensitivity (Get_Sensitivity_List (N)) then
               Visit_Fields (N, False, N);
            else
               Visit_Chain (Get_Declaration_Chain (N), False, N);
               Visit_Chain (Get_Sequential_Statement_Chain (N), True, N);
            end if;
         when Iir_Kind_Process_Statement =>
            Visit_Chain (Get_Declaration_Chain (N), False, N);
            Visit_Chain (Get_Sequential_Statement_Chain (N), True, N);
         when others =>
            Visit_Fields (N, Read, Proc);
      end case;
   end Visit;

   --  True if ATYPE is an array (of arrays) of an enumerated logic type with
   --  at most one resolution function: ieee.std_logic_1164.resolved, which
   --  returns the value of a single source.
   function Is_Logic_Array (Atype : Iir) return Boolean
   is
      use Name_Table;
      El : Iir;
      Res : Iir;
   begin
      if Get_Kind (Atype) not in Iir_Kinds_Array_Type_Definition
        or else not Is_Fully_Constrained_Type (Atype)
      then
         return False;
      end if;
      --  No resolution function for the array itself.
      if Get_Kind (Atype) = Iir_Kind_Array_Subtype_Definition then
         Res := Get_Resolution_Indication (Atype);
         if Res /= Null_Iir
           and then Get_Kind (Res) /= Iir_Kind_Array_Element_Resolution
         then
            return False;
         end if;
      end if;
      if Get_Resolved_Flag (Atype)
        and then not Get_Resolved_Flag (Get_Element_Subtype (Atype))
      then
         return False;
      end if;
      El := Get_Element_Subtype (Atype);
      if Get_Kind (El) in Iir_Kinds_Array_Type_Definition then
         return Is_Logic_Array (El);
      end if;
      if Get_Kind (Get_Base_Type (El)) /= Iir_Kind_Enumeration_Type_Definition
        or else Get_Nbr_Elements
                  (Get_Enumeration_Literal_List (Get_Base_Type (El))) > 256
      then
         return False;
      end if;
      if Get_Resolved_Flag (El) then
         if Get_Kind (El) /= Iir_Kind_Enumeration_Subtype_Definition
           or else Get_Resolution_Indication (El) = Null_Iir
         then
            --  The subtype std_logic itself.
            return Image (Get_Identifier (Get_Type_Declarator (El)))
              = "std_logic";
         end if;
         Res := Get_Resolution_Indication (El);
         return Get_Kind (Res) in Iir_Kinds_Denoting_Name
           and then Image (Get_Identifier (Get_Named_Entity (Res)))
                      = "resolved";
      end if;
      return True;
   end Is_Logic_Array;

   function Is_Bulk_Signal (Decl : Iir) return Boolean
   is
      Parent : Iir;
   begin
      if not Ada.Environment_Variables.Exists ("GHDL_BULK_SIGNALS")
        or else Get_Kind (Decl) /= Iir_Kind_Signal_Declaration
        or else Get_Guarded_Signal_Flag (Decl)
        or else Vhdl.Sem_Names.Has_External_Signal_Name
      then
         return False;
      end if;
      Parent := Get_Parent (Decl);
      if Get_Kind (Parent) not in Iir_Kind_Architecture_Body
        | Iir_Kind_Block_Statement
        | Iir_Kind_Generate_Statement_Body
      then
         return False;
      end if;
      if not Is_Logic_Array (Get_Type (Decl)) then
         return False;
      end if;

      Sig := Decl;
      Driver := Null_Iir;
      Bad := False;
      Visit_Chain (Get_Declaration_Chain (Parent), False, Null_Iir);
      Visit_Chain (Get_Concurrent_Statement_Chain (Parent), False, Null_Iir);
      if Bad or Driver = Null_Iir then
         return False;
      end if;

      if Ada.Environment_Variables.Value ("GHDL_BULK_SIGNALS") /= "verbose"
      then
         return True;
      end if;
      Ada.Text_IO.Put_Line
        (Ada.Text_IO.Standard_Error,
         "bulk signal: " & Name_Table.Image (Get_Identifier (Decl)));
      return True;
   end Is_Bulk_Signal;
end Trans_Bulk;
