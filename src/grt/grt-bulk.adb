--  EXPERIMENT (issue 3458): a whole array signal as one object.
--
--  This program is free software: you can redistribute it and/or modify
--  it under the terms of the GNU General Public License as published by
--  the Free Software Foundation, either version 2 of the License, or
--  (at your option) any later version.

with Ada.Unchecked_Conversion;
with System.Storage_Elements; use System.Storage_Elements;
with Grt.C; use Grt.C;
with Grt.Errors; use Grt.Errors;

package body Grt.Bulk is
   subtype Addr_Int is System.Storage_Elements.Integer_Address;

   type Bulk_Signal;
   type Bulk_Signal_Acc is access Bulk_Signal;
   type Bulk_Signal is record
      Val : System.Address;
      Drv : System.Address;
      Len : Ghdl_Index_Type;
      --  Range of the driver that differs from the value.
      Lo, Hi : Addr_Int;
      Pending : Boolean;
      Next : Bulk_Signal_Acc;
   end record;

   function To_Acc is new Ada.Unchecked_Conversion
     (System.Address, Bulk_Signal_Acc);
   function To_Addr is new Ada.Unchecked_Conversion
     (Bulk_Signal_Acc, System.Address);

   Pending_List : Bulk_Signal_Acc;

   function Memcmp (L, R : System.Address; Len : size_t) return int;
   pragma Import (C, Memcmp);

   procedure Memcpy (Dest, Src : System.Address; Len : size_t);
   pragma Import (C, Memcpy);

   function Ghdl_Bulk_Create (Val : System.Address; Len : Ghdl_Index_Type)
                             return System.Address
   is
   begin
      return To_Addr (new Bulk_Signal'(Val => Val,
                                       Drv => System.Null_Address,
                                       Len => Len,
                                       Lo | Hi => 0,
                                       Pending => False,
                                       Next => null));
   end Ghdl_Bulk_Create;

   procedure Ghdl_Bulk_Driver (Sig : System.Address; Drv : System.Address)
   is
      use System;
      S : constant Bulk_Signal_Acc := To_Acc (Sig);
   begin
      if S.Drv /= Null_Address and then S.Drv /= Drv then
         Internal_Error ("bulk signal: two drivers");
      end if;
      S.Drv := Drv;
   end Ghdl_Bulk_Driver;

   procedure Ghdl_Bulk_Assign (Sig : System.Address;
                               Drv : System.Address;
                               Val : System.Address;
                               Len : Ghdl_Index_Type)
   is
      S : constant Bulk_Signal_Acc := To_Acc (Sig);
      Lo, Hi : Addr_Int;
   begin
      if Memcmp (Drv, Val, size_t (Len)) = 0 then
         return;
      end if;
      Lo := To_Integer (Drv) - To_Integer (S.Drv);
      Hi := Lo + Addr_Int (Len);
      if S.Pending then
         S.Lo := Addr_Int'Min (S.Lo, Lo);
         S.Hi := Addr_Int'Max (S.Hi, Hi);
      else
         S.Lo := Lo;
         S.Hi := Hi;
         S.Pending := True;
         S.Next := Pending_List;
         Pending_List := S;
      end if;
   end Ghdl_Bulk_Assign;

   function Has_Pending return Boolean is
   begin
      return Pending_List /= null;
   end Has_Pending;

   procedure Update
   is
      S : Bulk_Signal_Acc;
   begin
      while Pending_List /= null loop
         S := Pending_List;
         Pending_List := S.Next;
         S.Pending := False;
         Memcpy (S.Val + Storage_Offset (S.Lo), S.Drv + Storage_Offset (S.Lo),
                 size_t (S.Hi - S.Lo));
      end loop;
   end Update;
end Grt.Bulk;
