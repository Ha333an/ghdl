--  EXPERIMENT (issue 3458): find the signals that can be a single object.
--
--  This program is free software: you can redistribute it and/or modify
--  it under the terms of the GNU General Public License as published by
--  the Free Software Foundation, either version 2 of the License, or
--  (at your option) any later version.

with Vhdl.Nodes; use Vhdl.Nodes;

package Trans_Bulk is
   --  Return True if signal declaration DECL is an array of logic values,
   --  assigned by simple zero-delay assignments of one process, and only
   --  its values are read.  Only if GHDL_BULK_SIGNALS is set.
   function Is_Bulk_Signal (Decl : Iir) return Boolean;
end Trans_Bulk;
