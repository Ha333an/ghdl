--  EXPERIMENT: native ieee.numeric_std operators in the run-time.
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
--
--  As a special exception, if other files instantiate generics from this
--  unit, or you link this unit with other files to produce an executable,
--  this unit does not by itself cause the resulting executable to be
--  covered by the GNU General Public License. This exception does not
--  however invalidate any other reasons why the executable file might be
--  covered by the GNU Public License.

with System; use System;
with Ada.Unchecked_Conversion;
with Grt.Processes; use Grt.Processes;

package body Grt.Numeric_Std is
   type Element_Array is array (Ghdl_Index_Type) of Ghdl_E8;
   type Element_Array_Acc is access Element_Array;
   function To_Element_Array_Acc is new Ada.Unchecked_Conversion
     (Address, Element_Array_Acc);
   function To_Address is new Ada.Unchecked_Conversion (Ghdl_Ptr, Address);

   --  Positions of std_ulogic values.
   Pos_X : constant Ghdl_E8 := 1;
   Pos_0 : constant Ghdl_E8 := 2;

   --  Value of a bit, or Meta for a metavalue.
   Meta : constant := 2;
   type Bit_Value is range 0 .. Meta;
   To_Bit : constant array (Ghdl_E8 range 0 .. 8) of Bit_Value :=
     --  U     X     0  1  Z     W     L  H  -
     (Meta, Meta, 0, 1, Meta, Meta, 0, 1, Meta);

   function Has_Metavalue (V : Element_Array_Acc; Len : Ghdl_Index_Type)
                          return Boolean is
   begin
      for I in 1 .. Len loop
         if To_Bit (V (I - 1)) = Meta then
            return True;
         end if;
      end loop;
      return False;
   end Has_Metavalue;

   procedure Add (Res : Ghdl_Str_Len_Ptr;
                  L : Element_Array_Acc;
                  L_Len : Ghdl_Index_Type;
                  R : Element_Array_Acc;
                  R_Len : Ghdl_Index_Type;
                  Is_Signed : Boolean)
   is
      Len : Ghdl_Index_Type;
      V : Element_Array_Acc;
      L_Ext, R_Ext : Bit_Value;
      A, B : Bit_Value;
      Sum : Natural;
   begin
      if L_Len = 0 or R_Len = 0 then
         Len := 0;
      else
         Len := Ghdl_Index_Type'Max (L_Len, R_Len);
      end if;
      V := To_Element_Array_Acc (Ghdl_Stack2_Allocate (Len));
      Res.Len := Len;
      Res.Str := To_Ghdl_C_String (V.all'Address);
      if Len = 0 then
         return;
      end if;

      if Has_Metavalue (L, L_Len) or else Has_Metavalue (R, R_Len) then
         for I in 1 .. Len loop
            V (I - 1) := Pos_X;
         end loop;
         return;
      end if;

      --  The bit used to extend the shorter operand.
      L_Ext := 0;
      R_Ext := 0;
      if Is_Signed then
         L_Ext := To_Bit (L (0));
         R_Ext := To_Bit (R (0));
      end if;

      --  Add from the rightmost bit; I is its distance from the right.
      Sum := 0;
      for I in 1 .. Len loop
         A := (if I <= L_Len then To_Bit (L (L_Len - I)) else L_Ext);
         B := (if I <= R_Len then To_Bit (R (R_Len - I)) else R_Ext);
         Sum := Sum / 2 + Natural (A) + Natural (B);
         V (Len - I) := Pos_0 + Ghdl_E8 (Sum mod 2);
      end loop;
   end Add;

   procedure Ghdl_Numeric_Std_Add_Uns (Res : Ghdl_Str_Len_Ptr;
                                       L : Ghdl_Ptr;
                                       L_Len : Ghdl_Index_Type;
                                       R : Ghdl_Ptr;
                                       R_Len : Ghdl_Index_Type) is
   begin
      Add (Res, To_Element_Array_Acc (To_Address (L)), L_Len,
           To_Element_Array_Acc (To_Address (R)), R_Len, False);
   end Ghdl_Numeric_Std_Add_Uns;

   procedure Ghdl_Numeric_Std_Add_Sgn (Res : Ghdl_Str_Len_Ptr;
                                       L : Ghdl_Ptr;
                                       L_Len : Ghdl_Index_Type;
                                       R : Ghdl_Ptr;
                                       R_Len : Ghdl_Index_Type) is
   begin
      Add (Res, To_Element_Array_Acc (To_Address (L)), L_Len,
           To_Element_Array_Acc (To_Address (R)), R_Len, True);
   end Ghdl_Numeric_Std_Add_Sgn;
end Grt.Numeric_Std;
