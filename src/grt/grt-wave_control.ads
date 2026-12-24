--  GHDL Run Time (GRT) - control of the waveform dumpers.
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
with Grt.Vhdl_Types; use Grt.Vhdl_Types;

--  Note: this package is also linked in libghdl (through the table of foreign
--  subprograms), so it must not depend on the simulation kernel.

package Grt.Wave_Control is
   pragma Preelaborate (Grt.Wave_Control);

   --  Subprograms that can be called by a design (as VHPIDIRECT foreign
   --  procedures) to resume or suspend the dump of the waveforms.  They have
   --  effect at the end of the current time step, and do nothing if there is
   --  no waveform file.
   procedure Ghdl_Wave_Start;
   procedure Ghdl_Wave_Stop;

   --  What a dumper has to do at the end of a time step.
   type Wave_Action is
     (
      --  Nothing (not yet started or suspended).
      Wave_None,

      --  Start or resume: dump the value of all signals.
      Wave_Dump_All,

      --  Dump the changes.
      Wave_Dump_Changes,

      --  The dump has just been suspended.
      Wave_Suspend
     );

   --  Compute the action for the current time step.  ACTIVE is the state of
   --  the dumper, initially False.  It is updated.  Nothing is dumped before
   --  START_TIME.
   procedure Next_Action (Start_Time : Std_Time;
                          Active : in out Boolean;
                          Action : out Wave_Action);
private
   pragma Export (C, Ghdl_Wave_Start, "ghdl_wave_start");
   pragma Export (C, Ghdl_Wave_Stop, "ghdl_wave_stop");
end Grt.Wave_Control;
