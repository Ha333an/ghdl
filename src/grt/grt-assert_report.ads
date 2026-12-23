--  GHDL Run Time (GRT) - report of VHDL assertions.
--  Copyright (C) 2026 Tristan Gingold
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

with Grt.Types; use Grt.Types;
with Grt.Severity; use Grt.Severity;
with Grt.Rtis_Addr; use Grt.Rtis_Addr;

--  Implement --assert-report: write a report of the VHDL assertions.
package Grt.Assert_Report is
   --  Called when a (non-psl) assertion failed.
   procedure Assert_Failed
     (Severity : Severity_Level; Loc : Ghdl_Location_Ptr);

   --  If not null, convert the context of a process (as registered) to its RTI
   --  context.  Used when the processes are registered without RTI.
   type Convert_Context_Acc is access
     function (Ctxt : Rti_Context) return Rti_Context;
   Convert_Context : Convert_Context_Acc := null;

   procedure Register;
end Grt.Assert_Report;
