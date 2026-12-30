--  EXPERIMENT (issue 3458): a whole array signal as one object.
--
--  This program is free software: you can redistribute it and/or modify
--  it under the terms of the GNU General Public License as published by
--  the Free Software Foundation, either version 2 of the License, or
--  (at your option) any later version.

with System;
with Grt.Types; use Grt.Types;

package Grt.Bulk is
   --  An array signal of one-byte elements, with a single driver, on which
   --  only values can be observed (no event, no sensitivity).

   --  VAL is the address of the LEN values of the signal.
   function Ghdl_Bulk_Create (Val : System.Address; Len : Ghdl_Index_Type)
                             return System.Address;

   --  DRV is the address of the values of the driver.
   procedure Ghdl_Bulk_Driver (Sig : System.Address; Drv : System.Address);

   --  The LEN bytes of the driver at DRV have been written.  VAL is the
   --  address of the corresponding values of the signal.
   procedure Ghdl_Bulk_Assign (Sig : System.Address;
                               Drv : System.Address;
                               Val : System.Address;
                               Len : Ghdl_Index_Type);

   --  True if a signal has to be updated.
   function Has_Pending return Boolean;
   pragma Inline (Has_Pending);

   --  Update the pending signals.
   procedure Update;
private
   pragma Export (C, Ghdl_Bulk_Create, "__ghdl_bulk_create");
   pragma Export (C, Ghdl_Bulk_Driver, "__ghdl_bulk_driver");
   pragma Export (C, Ghdl_Bulk_Assign, "__ghdl_bulk_assign");
end Grt.Bulk;
