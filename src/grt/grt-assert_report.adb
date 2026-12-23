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

with System; use System;
with Grt.Stdio; use Grt.Stdio;
with Grt.Errors; use Grt.Errors;
with Grt.Astdio; use Grt.Astdio;
with Grt.Hooks; use Grt.Hooks;
with Grt.Processes; use Grt.Processes;
with Grt.Rtis; use Grt.Rtis;
with Grt.Rtis_Utils; use Grt.Rtis_Utils;
with Grt.Signals; use Grt.Signals;
with Grt.Unithread; use Grt.Unithread;
with Grt.Table;

package body Grt.Assert_Report is
   --  Filename of the report.  Last character is NUL.
   Report_Filename : String_Access;
   Report_Stream : FILEs;
   Is_First : Boolean := True;
   Nbr_Failed : Ghdl_U32 := 0;
   Nbr_Passed : Ghdl_U32 := 0;

   --  Assertions that failed at least once.
   type Failure_Type is record
      --  Process that executed the assertion.
      Ctxt : Rti_Context;
      Loc : Ghdl_Location_Ptr;
      Count : Ghdl_U32;
      --  Highest severity.
      Severity : Severity_Level;
      --  Set when written.
      Done : Boolean;
   end record;

   package Failures is new Grt.Table
     (Table_Component_Type => Failure_Type,
      Table_Index_Type => Natural,
      Table_Low_Bound => 1,
      Table_Initial => 16);

   function Report_Option (Opt : String) return Boolean
   is
      Prefix : constant String := "--assert-report=";
      F : constant Natural := Opt'First;
      Len : constant Integer := Opt'Length - Prefix'Length;
   begin
      if Len <= 0 or else Opt (F .. F + Prefix'Length - 1) /= Prefix then
         return False;
      end if;
      Report_Filename := new String (1 .. Len + 1);
      Report_Filename (1 .. Len) := Opt (F + Prefix'Length .. Opt'Last);
      Report_Filename (Len + 1) := NUL;
      return True;
   end Report_Option;

   procedure Report_Help is
   begin
      Put_Line (" --assert-report=FILE  report result of the VHDL assertions"
                  & " at end of simulation");
   end Report_Help;

   procedure Assert_Failed
     (Severity : Severity_Level; Loc : Ghdl_Location_Ptr)
   is
      Proc : Process_Acc;
      Ctxt : Rti_Context;
   begin
      if Report_Filename = null then
         return;
      end if;

      Proc := Get_Current_Process;
      if Proc /= null then
         Ctxt := Get_Rti_Context (Proc);
      else
         --  During elaboration.
         Ctxt := Null_Context;
      end if;

      for I in Failures.First .. Failures.Last loop
         declare
            F : Failure_Type renames Failures.Table (I);
         begin
            if F.Loc = Loc and then F.Ctxt = Ctxt then
               if F.Count /= Ghdl_U32'Last then
                  F.Count := F.Count + 1;
               end if;
               if Severity > F.Severity then
                  F.Severity := Severity;
               end if;
               return;
            end if;
         end;
      end loop;
      Failures.Append ((Ctxt => Ctxt,
                        Loc => Loc,
                        Count => 1,
                        Severity => Severity,
                        Done => False));
   end Assert_Failed;

   --  Write an entry.  LABEL can be null, FAIL is 0 if the assertion has never
   --  failed.
   procedure Write_Entry (Ctxt : Rti_Context;
                          Label : Ghdl_C_String;
                          Filename : Ghdl_C_String;
                          Line : Ghdl_U32;
                          Fail : Natural)
   is
      F : constant FILEs := Report_Stream;
   begin
      if Is_First then
         Is_First := False;
      else
         Put_Line (F, ",");
      end if;

      Put (F, " { ""name"": """);
      if Ctxt /= Null_Context then
         Put (F, Ctxt);
      end if;
      if Label /= null then
         Put (F, '.');
         Put (F, Label);
      end if;
      Put_Line (F, """,");
      Put (F, "   ""file"": """);
      Put (F, Filename);
      Put_Line (F, """,");
      Put (F, "   ""line"": ");
      Put_U32 (F, Line);
      Put_Line (F, ",");
      Put (F, "   ""failure-count"": ");
      if Fail = 0 then
         Put_Line (F, "0,");
         Put (F, "   ""status"": ""passed""}");
         Nbr_Passed := Nbr_Passed + 1;
      else
         Put_U32 (F, Failures.Table (Fail).Count);
         Put_Line (F, ",");
         Put (F, "   ""severity"": """);
         case Failures.Table (Fail).Severity is
            when Note_Severity =>
               Put (F, "note");
            when Warning_Severity =>
               Put (F, "warning");
            when Error_Severity =>
               Put (F, "error");
            when Failure_Severity =>
               Put (F, "failure");
         end case;
         Put_Line (F, """,");
         Put (F, "   ""status"": ""failed""}");
         Nbr_Failed := Nbr_Failed + 1;
         Failures.Table (Fail).Done := True;
      end if;
   end Write_Entry;

   --  Return the index of the failure for the assertion at LINECOL of process
   --  CTXT, or 0.
   function Find_Failure (Ctxt : Rti_Context;
                          Filename : Ghdl_C_String;
                          Linecol : Ghdl_Index_Type) return Natural
   is
      Line : constant Ghdl_U32 := Get_Linecol_Line (Linecol);
      Col : constant Ghdl_U32 := Get_Linecol_Col (Linecol);
   begin
      for I in Failures.First .. Failures.Last loop
         declare
            F : Failure_Type renames Failures.Table (I);
         begin
            if F.Ctxt = Ctxt
              and then Ghdl_U32 (F.Loc.Line) = Line
              and then Ghdl_U32'Min (Ghdl_U32 (F.Loc.Col), 255) = Col
              and then strcmp (F.Loc.Filename, Filename) = 0
            then
               return I;
            end if;
         end;
      end loop;
      return 0;
   end Find_Failure;

   function Process (Ctxt : Rti_Context; Rti : Ghdl_Rti_Access)
                    return Traverse_Result
   is
      Stmt : Ghdl_Rtin_Psl_Directive_Acc;
      Filename : Ghdl_C_String;
   begin
      if Rti.Kind = Ghdl_Rtik_Assert then
         Stmt := To_Ghdl_Rtin_Psl_Directive_Acc (Rti);
         Filename := Get_Filename (Ctxt);
         Write_Entry (Ctxt, Stmt.Name, Filename,
                      Get_Linecol_Line (Stmt.Linecol),
                      Find_Failure (Ctxt, Filename, Stmt.Linecol));
      end if;
      return Traverse_Ok;
   end Process;

   function Assert_Traverse_Blocks is new Traverse_Blocks (Process);

   --  Called at the end of the simulation.
   procedure Report_End
   is
      Mode : constant String := "wt" & NUL;
      Status : Traverse_Result;
      F : FILEs;
   begin
      if Report_Filename = null then
         return;
      end if;

      F := fopen (Report_Filename.all'Address, Mode'Address);
      if F = NULL_Stream then
         Error_S ("cannot open ");
         Error_E (Report_Filename (Report_Filename'First
                                     .. Report_Filename'Last - 1));
      end if;
      Report_Stream := F;

      if Convert_Context /= null then
         for I in Failures.First .. Failures.Last loop
            if Failures.Table (I).Ctxt /= Null_Context then
               Failures.Table (I).Ctxt :=
                 Convert_Context (Failures.Table (I).Ctxt);
            end if;
         end loop;
      end if;

      Put_Line (F, "{ ""details"" : [");

      --  Assertions of the processes.
      Status := Assert_Traverse_Blocks (Get_Top_Context);
      pragma Assert (Status = Traverse_Ok or Status = Traverse_Skip);

      --  Failures of the other ones (in subprograms).
      for I in Failures.First .. Failures.Last loop
         if not Failures.Table (I).Done then
            Write_Entry (Failures.Table (I).Ctxt, null,
                         Failures.Table (I).Loc.Filename,
                         Ghdl_U32 (Failures.Table (I).Loc.Line), I);
         end if;
      end loop;

      Put_Line (F, "],");
      Put_Line (F, " ""summary"" : {");
      Put (F, "  ""assert"": ");
      Put_U32 (F, Nbr_Failed + Nbr_Passed);
      Put_Line (F, ",");
      Put (F, "  ""assert-failure"": ");
      Put_U32 (F, Nbr_Failed);
      Put_Line (F, ",");
      Put (F, "  ""assert-pass"": ");
      Put_U32 (F, Nbr_Passed);
      Put_Line (F, "}");
      Put_Line (F, "}");
      fclose (F);
   end Report_End;

   Report_Hooks : aliased constant Hooks_Type :=
     (Desc => new String'("assert: display status of VHDL assertions"),
      Option => Report_Option'Access,
      Help => Report_Help'Access,
      Init => null,
      Start => null,
      Finish => Report_End'Access);

   procedure Register is
   begin
      Register_Hooks (Report_Hooks'Access);
   end Register;
end Grt.Assert_Report;
