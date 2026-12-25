--  Semantic analysis pass for PSL.
--  Copyright (C) 2009 Tristan Gingold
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

with Types; use Types;
with Errorout; use Errorout;
with Flags; use Flags;
with Libraries;

with PSL.Types; use PSL.Types;
with PSL.Nodes; use PSL.Nodes;
with PSL.Subsets;
with PSL.Hash;
with PSL.Rewrites;
with PSL.Errors; use PSL.Errors;

with Vhdl.Sem;
with Vhdl.Nodes_Meta;
with Vhdl.Sem_Expr;
with Vhdl.Sem_Inst;
with Vhdl.Sem_Stmts; use Vhdl.Sem_Stmts;
with Vhdl.Sem_Scopes;
with Vhdl.Sem_Names;
with Vhdl.Sem_Lib;
with Vhdl.Sem_Decls;
with Vhdl.Utils; use Vhdl.Utils;
with Vhdl.Evaluation; use Vhdl.Evaluation;
with Vhdl.Std_Package;
with Vhdl.Ieee.Std_Logic_1164;
with Vhdl.Errors; use Vhdl.Errors;
with Vhdl.Xrefs; use Vhdl.Xrefs;
with Vhdl.Comments; use Vhdl.Comments;

package body Vhdl.Sem_Psl is
   procedure Sem_Psl_Directive_Clock (Stmt : Iir; Prop : in out PSL_Node);

   --  Current clock (either the default one or explicit one).
   --  Used to check by inner expressions (like builtin prev()) the presence
   --  of a clock.
   Current_Clock : PSL_Node;

   --  Return TRUE iff Atype is a PSL boolean type.
   --  See PSL1.1 5.1.2  Boolean expressions
   function Is_Psl_Boolean_Type (Atype : Iir) return Boolean
   is
      Btype : Iir;
   begin
      if Atype = Null_Iir then
         return False;
      end if;
      Btype := Get_Base_Type (Atype);
      return Btype = Vhdl.Std_Package.Boolean_Type_Definition
        or else Btype = Vhdl.Std_Package.Bit_Type_Definition
        or else Btype = Vhdl.Ieee.Std_Logic_1164.Std_Ulogic_Type;
   end Is_Psl_Boolean_Type;

   --  Return TRUE if EXPR type is a PSL boolean type.
   function Is_Psl_Boolean_Expr (Expr : Iir) return Boolean
   is
      Etype : constant Iir := Get_Type (Expr);
   begin
      --  In case of overload, consider the expression not as a PSL boolean.
      --  It couldn't be resolved, so there will be an error, unless the whole
      --  property is used in an assertion and the assertion is not considered
      --  as a PSL assertion.
      if Sem_Names.Is_Overload_List (Etype) then
         return False;
      end if;

      return Is_Psl_Boolean_Type (Etype);
   end Is_Psl_Boolean_Expr;

   function Is_Psl_Bit_Type (Atype : Iir) return Boolean
   is
      Btype : constant Iir := Get_Base_Type (Atype);
   begin
      return Btype = Vhdl.Std_Package.Bit_Type_Definition
        or else Btype = Vhdl.Ieee.Std_Logic_1164.Std_Ulogic_Type;
   end Is_Psl_Bit_Type;

   function Is_Psl_Bitvector_Type (Atype : Iir) return Boolean is
   begin
      if not Is_One_Dimensional_Array_Type (Atype) then
         return False;
      end if;
      return Is_Psl_Bit_Type (Get_Element_Subtype (Atype));
   end Is_Psl_Bitvector_Type;

   --  Set when a clocked function (prev, stable, rose or fell) is analyzed.
   Has_Clocked_Builtin : Boolean := False;

   --  Analyze the clock expression of a PSL built-in function.
   --
   --  IEEE1850 5.2.3 Built-in functions
   --  The clock is a clock expression, so any boolean expression.
   function Sem_Builtin_Clock (Clock : Iir) return Iir
   is
      use Vhdl.Sem_Expr;
      use Vhdl.Std_Package;
      Res : Iir;
      Res_Type : Iir;
   begin
      Res := Sem_Expression_Wildcard (Clock, Wildcard_Psl_Boolean_Type);
      if Res = Null_Iir then
         return Clock;
      end if;
      Res_Type := Get_Type (Res);
      if Is_Error (Res_Type) then
         return Res;
      end if;
      if Res_Type = Null_Iir
        or else not Sem_Names.Is_Defined_Type (Res_Type)
      then
         --  Not yet resolved, prefer boolean.
         return Sem_Expression (Res, Boolean_Type_Definition);
      end if;
      if not Is_Psl_Boolean_Type (Res_Type) then
         Error_Msg_Sem (+Res, "type of clock expression must be boolean");
      end if;
      return Res;
   end Sem_Builtin_Clock;

   function Sem_Prev_Builtin (Call : Iir; Atype : Iir) return Iir
   is
      use Vhdl.Sem_Expr;
      use Vhdl.Std_Package;
      Expr  : Iir;
      Count : Iir;
      Clock : Iir;
      First : Boolean;
   begin
      Has_Clocked_Builtin := True;

      Expr := Get_Expression (Call);
      First := Is_Expr_Not_Analyzed (Expr);
      Expr := Sem_Expression_Ov (Expr, Atype);
      if Expr /= Null_Iir then
         Set_Expression (Call, Expr);
         Set_Type (Call, Get_Type (Expr));
         Set_Expr_Staticness (Call, None);
      end if;

      if First then
         --  Analyze count and clock only once.
         Count := Get_Count_Expression (Call);
         if Count /= Null_Iir then
            Count := Sem_Expression_Wildcard
              (Count, Wildcard_Any_Integer_Type);
            Count := Eval_Expr (Count);
            Set_Count_Expression (Call, Count);
         end if;

         Clock := Get_Clock_Expression (Call);
         if Clock /= Null_Iir then
            Clock := Sem_Builtin_Clock (Clock);
            Set_Clock_Expression (Call, Clock);
         else
            if Current_Clock /= Null_PSL_Node then
               Set_Default_Clock (Call, Current_Clock);
            else
               Error_Msg_Sem (+Call, "no clock for PSL prev builtin");
            end if;
         end if;
      end if;

      return Call;
   end Sem_Prev_Builtin;

   function Sem_Clock_Builtin (Call : Iir) return Iir
   is
      use Vhdl.Sem_Expr;
      use Vhdl.Std_Package;
      Expr  : Iir;
      Clock : Iir;
      First : Boolean;
   begin
      Has_Clocked_Builtin := True;

      Expr := Get_Expression (Call);
      First := Is_Expr_Not_Analyzed (Expr);
      Expr := Sem_Expression (Expr, Null_Iir);
      if Expr /= Null_Iir then
         Set_Expression (Call, Expr);
         Set_Type (Call, Vhdl.Std_Package.Boolean_Type_Definition);
         Set_Expr_Staticness (Call, None);
      end if;

      if First then
         --  Analyze clock only once.
         Clock := Get_Clock_Expression (Call);
         if Clock /= Null_Iir then
            Clock := Sem_Builtin_Clock (Clock);
            Set_Clock_Expression (Call, Clock);
         else
            if Current_Clock = Null_PSL_Node then
               Error_Msg_Sem (+Call, "no clock for %n", +Call);
            else
               Set_Default_Clock (Call, Current_Clock);
            end if;
         end if;
      end if;

      return Call;
   end Sem_Clock_Builtin;

   function Sem_Onehot_Builtin (Call : Iir) return Iir
   is
      use Vhdl.Sem_Expr;
      use Vhdl.Std_Package;
      Expr : Iir;
   begin
      Expr := Get_Expression (Call);
      Expr := Sem_Expression (Expr, Null_Iir);
      if Expr /= Null_Iir then
         Set_Expression (Call, Expr);
         Set_Type (Call, Vhdl.Std_Package.Boolean_Type_Definition);
         Set_Expr_Staticness (Call, None);
         if not Is_Psl_Bitvector_Type (Get_Type (Expr)) then
            Error_Msg_Sem (+Call, "type of parameter must be bitvector");
         end if;
      end if;
      return Call;
   end Sem_Onehot_Builtin;

   function Sem_Countones_Builtin (Call : Iir) return Iir
   is
      Res : Iir;
   begin
      --  Same parameter as onehot, but the result is a number.
      Res := Sem_Onehot_Builtin (Call);
      Set_Type (Res, Vhdl.Std_Package.Natural_Subtype_Definition);
      return Res;
   end Sem_Countones_Builtin;

   function Sem_Isunknown_Builtin (Call : Iir) return Iir
   is
      Expr : Iir;
   begin
      Expr := Vhdl.Sem_Expr.Sem_Expression (Get_Expression (Call), Null_Iir);
      if Expr /= Null_Iir then
         Set_Expression (Call, Expr);
         if not Is_Psl_Bitvector_Type (Get_Type (Expr))
           and then not Is_Psl_Bit_Type (Get_Type (Expr))
         then
            Error_Msg_Sem
              (+Call, "type of parameter must be bit or bitvector");
         end if;
      end if;
      Set_Type (Call, Vhdl.Std_Package.Boolean_Type_Definition);
      Set_Expr_Staticness (Call, None);
      return Call;
   end Sem_Isunknown_Builtin;
   --  True while analyzing a declaration with parameters.
   In_Parameterized_Decl : Boolean := False;

   --  Return the replacement for a name, or Null_Iir to keep it.
   type Replace_Name_Acc is access function (Name : Iir) return Iir;

   --  Call REPL on all the simple names in the expression tree N (excluding
   --  N itself), and replace them.  References are not followed.
   procedure Replace_Names (N : Iir; Repl : Replace_Name_Acc)
   is
      use Vhdl.Nodes_Meta;

      function Replace_One (El : Iir) return Iir
      is
         Res : Iir;
      begin
         if El = Null_Iir then
            return Null_Iir;
         end if;
         if Get_Kind (El) = Iir_Kind_Simple_Name then
            Res := Repl.all (El);
            if Res /= Null_Iir then
               return Res;
            end if;
         end if;
         Replace_Names (El, Repl);
         return El;
      end Replace_One;

      Fields : constant Fields_Array := Get_Fields (Get_Kind (N));

      --  Fields of N can also refer to an owned child (like the limits of a
      --  range).
      procedure Update_References (Old : Iir; Repl_El : Iir) is
      begin
         for I in Fields'Range loop
            if Get_Field_Type (Fields (I)) = Type_Iir
              and then Get_Field_Attribute (Fields (I)) = Attr_Ref
              and then Get_Iir (N, Fields (I)) = Old
            then
               Set_Iir (N, Fields (I), Repl_El);
            end if;
         end loop;
      end Update_References;

      F : Fields_Enum;
      Owned : Boolean;
   begin
      for I in Fields'Range loop
         F := Fields (I);
         case Get_Field_Attribute (F) is
            when Attr_None
              | Attr_Chain =>
               --  The formal is a name of the callee.
               Owned := F /= Field_Formal;
            when Attr_Maybe_Ref
              | Attr_Of_Maybe_Ref =>
               Owned := not Get_Is_Ref (N);
            when others =>
               Owned := False;
         end case;
         if Owned then
            case Get_Field_Type (F) is
               when Type_Iir =>
                  if Get_Field_Attribute (F) = Attr_Chain then
                     declare
                        El : Iir;
                     begin
                        El := Get_Iir (N, F);
                        while El /= Null_Iir loop
                           Replace_Names (El, Repl);
                           El := Get_Chain (El);
                        end loop;
                     end;
                  else
                     declare
                        El : constant Iir := Get_Iir (N, F);
                        Res : Iir;
                     begin
                        Res := Replace_One (El);
                        if Res /= El then
                           Set_Iir (N, F, Res);
                           Update_References (El, Res);
                        end if;
                     end;
                  end if;
               when Type_Iir_Flist =>
                  declare
                     L : constant Iir_Flist := Get_Iir_Flist (N, F);
                  begin
                     if L /= Null_Iir_Flist
                       and then L not in Iir_Flist_All .. Iir_Flist_Others
                     then
                        for J in 0 .. Get_Nbr_Elements (L) - 1 loop
                           Set_Nth_Element
                             (L, J, Replace_One (Get_Nth_Element (L, J)));
                        end loop;
                     end if;
                  end;
               when others =>
                  null;
            end case;
         end if;
      end loop;
   end Replace_Names;

   --  Set by Find_Parameter.
   Parameter_Found : Boolean;

   --  If NAME is a reference to a PSL parameter, return its declaration.
   function Get_Referenced_Parameter (Name : Iir) return PSL_Node
   is
      Ent : Iir;
   begin
      if Get_Kind (Name) /= Iir_Kind_Simple_Name then
         return Null_PSL_Node;
      end if;
      Ent := Get_Named_Entity (Name);
      if Ent = Null_Iir
        or else Get_Kind (Ent) /= Iir_Kind_Psl_Boolean_Parameter
      then
         return Null_PSL_Node;
      end if;
      return Get_Psl_Declaration (Ent);
   end Get_Referenced_Parameter;

   function Find_Parameter (Name : Iir) return Iir
   is
      Param : constant PSL_Node := Get_Referenced_Parameter (Name);
   begin
      if Param /= Null_PSL_Node then
         Parameter_Found := True;
         --  The actual must be available as an HDL expression.
         Set_In_HDL_Flag (Param, True);
      end if;
      return Null_Iir;
   end Find_Parameter;

   --  Return True iff there is a reference to a PSL parameter in EXPR, and
   --  mark all the parameters referenced.
   function Has_Parameter (Expr : Iir) return Boolean is
   begin
      Parameter_Found := False;
      if Get_Kind (Expr) = Iir_Kind_Simple_Name then
         if Find_Parameter (Expr) /= Null_Iir then
            raise Internal_Error;
         end if;
      else
         Replace_Names (Expr, Find_Parameter'Access);
      end if;
      return Parameter_Found;
   end Has_Parameter;

   --  Return the actual for NAME, if NAME is a PSL parameter.
   function Replace_Parameter (Name : Iir) return Iir
   is
      Param : constant PSL_Node := Get_Referenced_Parameter (Name);
      Actual : PSL_Node;
      Res : Iir;
   begin
      if Param = Null_PSL_Node then
         return Null_Iir;
      end if;
      Actual := Get_Actual (Param);
      case Get_Kind (Actual) is
         when N_Number =>
            Res := Create_Iir (Iir_Kind_Integer_Literal);
            Location_Copy (Res, Name);
            Set_Value (Res, Int64 (Get_Value (Actual)));
            Set_Type (Res, Get_Type (Get_Named_Entity (Name)));
            Set_Expr_Staticness (Res, Locally);
            return Res;
         when N_HDL_Expr
           | N_HDL_Bool =>
            return Sem_Inst.Copy_Expression (Get_HDL_Node (Actual));
         when others =>
            Error_Kind ("replace_parameter", Actual);
      end case;
   end Replace_Parameter;

   --  Recompute the staticness of the numeric expression EXPR once the
   --  parameters have been replaced.
   procedure Update_Staticness (Expr : Iir) is
   begin
      case Get_Kind (Expr) is
         when Iir_Kinds_Dyadic_Operator =>
            Update_Staticness (Get_Left (Expr));
            Update_Staticness (Get_Right (Expr));
            if Get_Implicit_Definition (Get_Implementation (Expr))
              in Iir_Predefined_Implicit
            then
               Set_Expr_Staticness
                 (Expr, Min (Get_Expr_Staticness (Get_Left (Expr)),
                             Get_Expr_Staticness (Get_Right (Expr))));
            end if;
         when Iir_Kinds_Monadic_Operator =>
            Update_Staticness (Get_Operand (Expr));
            if Get_Implicit_Definition (Get_Implementation (Expr))
              in Iir_Predefined_Implicit
            then
               Set_Expr_Staticness
                 (Expr, Get_Expr_Staticness (Get_Operand (Expr)));
            end if;
         when Iir_Kind_Parenthesis_Expression =>
            Update_Staticness (Get_Expression (Expr));
            Set_Expr_Staticness
              (Expr, Get_Expr_Staticness (Get_Expression (Expr)));
         when others =>
            null;
      end case;
   end Update_Staticness;

   --  Return the N_Number for static expression EXPR.
   function Build_Number (Expr : Iir; Origin : PSL_Node) return PSL_Node
   is
      Res : PSL_Node;
      Val : Int64;
   begin
      Res := Create_Node (N_Number);
      Set_Location (Res, Get_Location (Expr));
      Set_Origin (Res, Origin);
      if Get_Kind (Expr) /= Iir_Kind_Integer_Literal then
         --  Overflow.
         Error_Msg_Sem (+Expr, "invalid number");
         Val := 0;
      else
         Val := Get_Value (Expr);
         if Val < 0 then
            Error_Msg_Sem (+Expr, "number cannot be negative");
            Val := 0;
         elsif Val > Int64 (Uns32'Last) then
            Error_Msg_Sem (+Expr, "number is too large");
            Val := 0;
         end if;
      end if;
      Set_Value (Res, Uns32 (Val));
      return Res;
   end Build_Number;

   --  Analyze an expression of any integer type.
   function Sem_Integer_Expression (Expr : Iir) return Iir
   is
      Res : Iir;
   begin
      Res := Sem_Expr.Sem_Expression_Wildcard
        (Expr, Std_Package.Wildcard_Any_Integer_Type);
      if Res /= Null_Iir
        and then not Sem_Expr.Is_Expr_Fully_Analyzed (Res)
      then
         --  Literals and overloaded operators.
         Res := Sem_Expr.Sem_Expression_Ov
           (Res, Std_Package.Integer_Type_Definition);
      end if;
      if Res /= Null_Iir and then Is_Error (Get_Type (Res)) then
         return Null_Iir;
      end if;
      return Res;
   end Sem_Integer_Expression;

   --  Return True during the elaboration of a property.
   function Has_Eval_HDL_Number return Boolean
   is
      use type PSL.Rewrites.Copy_HDL_Acc;
   begin
      return PSL.Rewrites.Eval_HDL_Number /= null;
   end Has_Eval_HDL_Number;

   --  See PSL.Rewrites.Copy_HDL_Actual
   function Copy_HDL_Actual (N : PSL_Node) return PSL_Node
   is
      Expr : Iir;
      Param : PSL_Node;
   begin
      Expr := Get_HDL_Node (N);
      if not Has_Parameter (Expr) then
         if Has_Eval_HDL_Number then
            return PSL.Rewrites.Eval_HDL_Number.all (N);
         end if;
         return N;
      end if;

      Param := Get_Referenced_Parameter (Expr);
      if Param /= Null_PSL_Node then
         --  Just a parameter.
         return Get_Actual (Param);
      end if;

      Expr := Sem_Inst.Copy_Expression (Expr);
      Replace_Names (Expr, Replace_Parameter'Access);

      if Get_Kind (Get_Base_Type (Get_Type (Expr)))
        = Iir_Kind_Integer_Type_Definition
      then
         --  This is a number.
         Update_Staticness (Expr);
         if Get_Expr_Staticness (Expr) = Locally then
            Expr := Eval_Expr (Expr);
         elsif Has_Eval_HDL_Number then
            return PSL.Rewrites.Eval_HDL_Number.all
              (PSL.Hash.Get_PSL_Node (HDL_Node (Expr), Get_Location (Expr)));
         else
            Error_Msg_Sem (+Expr, "number must be locally static");
         end if;
         return Build_Number (Expr, N);
      else
         return PSL.Hash.Get_PSL_Node (HDL_Node (Expr), Get_Location (Expr));
      end if;
   end Copy_HDL_Actual;

   --  Return True iff the value of number EXPR is not known by analysis.
   --  PSL parameters are not considered: only their actuals matter.
   function Is_Elab_Expression (Expr : Iir) return Boolean is
   begin
      case Get_Kind (Expr) is
         when Iir_Kinds_Dyadic_Operator =>
            return Is_Elab_Expression (Get_Left (Expr))
              or else Is_Elab_Expression (Get_Right (Expr));
         when Iir_Kinds_Monadic_Operator =>
            return Is_Elab_Expression (Get_Operand (Expr));
         when Iir_Kind_Parenthesis_Expression =>
            return Is_Elab_Expression (Get_Expression (Expr));
         when others =>
            return Get_Referenced_Parameter (Expr) = Null_PSL_Node
              and then Get_Expr_Staticness (Expr) /= Locally;
      end case;
   end Is_Elab_Expression;

   --  See PSL.Rewrites.Is_Elab_Number
   function Is_Elab_Number (N : PSL_Node) return Boolean
   is
      Expr : constant Iir := Get_HDL_Node (N);
      Expr_Type : Iir;
   begin
      Expr_Type := Get_Type (Expr);
      if Expr_Type = Null_Iir
        or else Sem_Names.Is_Overload_List (Expr_Type)
        or else (Get_Kind (Get_Base_Type (Expr_Type))
                   /= Iir_Kind_Integer_Type_Definition)
      then
         --  Error or not a number.
         return False;
      end if;
      return Is_Elab_Expression (Expr);
   end Is_Elab_Number;

   --  Identifier and value of the current replicator.
   Forall_Id : Name_Id;
   Forall_Is_Bool : Boolean;
   Forall_Value : Int64;

   function Replace_Forall_Name (Name : Iir) return Iir
   is
      Res : Iir;
   begin
      if Get_Identifier (Name) /= Forall_Id then
         return Null_Iir;
      end if;
      if Forall_Is_Bool then
         if Forall_Value = 0 then
            return Build_Simple_Name (Std_Package.Boolean_False, Name);
         else
            return Build_Simple_Name (Std_Package.Boolean_True, Name);
         end if;
      else
         Res := Create_Iir (Iir_Kind_Integer_Literal);
         Location_Copy (Res, Name);
         Set_Value (Res, Forall_Value);
         return Res;
      end if;
   end Replace_Forall_Name;

   --  Copy an HDL expression not yet analyzed, and replace the identifier of
   --  the current replicator by its value.
   function Copy_Forall_HDL (N : PSL_Node) return PSL_Node
   is
      Expr : Iir;
      Repl : Iir;
      Res : PSL_Node;
   begin
      Expr := Sem_Inst.Copy_Expression (Get_HDL_Node (N));
      Repl := Null_Iir;
      if Get_Kind (Expr) = Iir_Kind_Simple_Name then
         Repl := Replace_Forall_Name (Expr);
      end if;
      if Repl /= Null_Iir then
         Expr := Repl;
      else
         Replace_Names (Expr, Replace_Forall_Name'Access);
      end if;
      Res := Create_Node (N_HDL_Expr);
      Set_Location (Res, Get_Location (N));
      Set_HDL_Node (Res, HDL_Node (Expr));
      return Res;
   end Copy_Forall_HDL;

   --  Convert VHDL and/or/not nodes to PSL nodes.
   function Convert_Bool (Expr : Iir) return PSL_Node;

   function Convert_Bool_Dyadic_Operator (Expr : Iir; Kind : PSL.Nodes.Nkind)
                                         return PSL_Node
   is
      Left  : constant Iir := Get_Left (Expr);
      Right : constant Iir := Get_Right (Expr);
      N : PSL_Node;
   begin
      if Is_Psl_Boolean_Expr (Left)
        and then Is_Psl_Boolean_Expr (Right)
      then
         N := Create_Node (Kind);
         Set_Location (N, Get_Location (Expr));
         Set_Left (N, Convert_Bool (Left));
         Set_Right (N, Convert_Bool (Right));
         Free_Iir (Expr);
         return N;
      else
         return Null_PSL_Node;
      end if;
   end Convert_Bool_Dyadic_Operator;

   function Convert_Bool_Monadic_Operator (Expr : Iir; Kind : PSL.Nodes.Nkind)
                                          return PSL_Node
   is
      Operand : constant Iir := Get_Operand (Expr);
      N : PSL_Node;
   begin
      if Is_Psl_Boolean_Expr (Operand) then
         N := Create_Node (Kind);
         Set_Location (N, Get_Location (Expr));
         Set_Boolean (N, Convert_Bool (Operand));
         Free_Iir (Expr);
         return N;
      else
         return Null_PSL_Node;
      end if;
   end Convert_Bool_Monadic_Operator;

   --  Convert VHDL and/or/not nodes to PSL nodes.
   function Convert_Bool (Expr : Iir) return PSL_Node
   is
      Res : PSL_Node;
   begin
      case Get_Kind (Expr) is
         when Iir_Kind_And_Operator =>
            Res := Convert_Bool_Dyadic_Operator (Expr, N_And_Bool);
            if Res /= Null_PSL_Node then
               return Res;
            end if;
         when Iir_Kind_Or_Operator =>
            Res := Convert_Bool_Dyadic_Operator (Expr, N_Or_Bool);
            if Res /= Null_PSL_Node then
               return Res;
            end if;
         when Iir_Kind_Not_Operator =>
            Res := Convert_Bool_Monadic_Operator (Expr, N_Not_Bool);
            if Res /= Null_PSL_Node then
               return Res;
            end if;
         when Iir_Kinds_Name =>
            --  Get the named entity for names in order to hash it.
            declare
               Name : Iir;
               Hnode : PSL_Node;
               N : PSL_Node;
            begin
               Name := Get_Named_Entity (Expr);
               if Name /= Null_Iir
                 and then Get_Kind (Name) = Iir_Kind_Psl_Boolean_Parameter
               then
                  --  Keep parameters visible in the PSL tree, so that they
                  --  can be replaced by the actual.
                  return Get_Psl_Declaration (Name);
               end if;
               if Name /= Null_Iir then
                  Hnode := PSL.Hash.Get_PSL_Node
                    (HDL_Node (Name), Get_Location (Name));
                  N := Create_Node (N_HDL_Expr);
                  Set_Location (N, Get_Location (Expr));
                  Set_HDL_Node (N, HDL_Node (Expr));
                  Set_HDL_Hash (N, Hnode);
                  return N;
               end if;
            end;
         when Iir_Kind_Parenthesis_Expression =>
            --  Look for parameters within the parentheses.
            if In_Parameterized_Decl
              and then Is_Psl_Boolean_Expr (Get_Expression (Expr))
            then
               return Convert_Bool (Get_Expression (Expr));
            end if;
         when others =>
            null;
      end case;

      --  Default.
      if In_Parameterized_Decl and then Has_Parameter (Expr) then
         --  Parameters are replaced when the declaration is instantiated.
         null;
      end if;
      return PSL.Hash.Get_PSL_Node (HDL_Node (Expr), Get_Location (Expr));
   end Convert_Bool;

   --  Return the interpretation of overload list LIST that is a PSL boolean,
   --  or Null_Iir if there is no such interpretation or if it is ambiguous.
   --  Literals '0' and '1' are not ambiguous, as they have the same meaning
   --  for bit and std_ulogic.
   function Resolve_Psl_Boolean (List : Iir) return Iir
   is
      Res : Iir;
      It : List_Iterator;
      El : Iir;
   begin
      Res := Null_Iir;
      It := List_Iterate (Get_Overload_List (List));
      while Is_Valid (It) loop
         El := Get_Element (It);
         if (Get_Kind (El) = Iir_Kind_Enumeration_Literal
               or else Is_Function_Declaration (El))
           and then Is_Psl_Boolean_Type (Get_Type (El))
         then
            if Res = Null_Iir then
               Res := El;
            elsif Get_Kind (El) /= Iir_Kind_Enumeration_Literal
              or else Get_Kind (Res) /= Iir_Kind_Enumeration_Literal
            then
               return Null_Iir;
            end if;
         end if;
         Next (It);
      end loop;
      return Res;
   end Resolve_Psl_Boolean;

   --  Analyze an HDL expression.  This may mostly a wrapper except in the
   --  case when the expression is in fact a PSL expression.
   function Sem_Hdl_Expr (N : PSL_Node) return PSL_Node
   is
      use Sem_Names;

      Expr : Iir;
      Expr_Type : Iir;
      Name : Iir;
      Decl : PSL_Node;
      Res : PSL_Node;
   begin
      Expr := Get_HDL_Node (N);
      if Get_Kind (Expr) in Iir_Kinds_Name then
         Sem_Name (Expr);
         if Is_Overload_List (Get_Named_Entity (Expr)) then
            Name := Resolve_Psl_Boolean (Get_Named_Entity (Expr));
            if Name = Null_Iir then
               Error_Msg_Sem (+Expr, "can't resolve overload for %n", +Expr);
               Name := Create_Error (Expr);
            end if;
            Set_Named_Entity (Expr, Name);
         end if;
         Expr := Finish_Sem_Name (Expr);
         Set_HDL_Node (N, Expr);

         Name := Strip_Denoting_Name (Expr);

         case Get_Kind (Name) is
            when Iir_Kind_Error =>
               return N;
            when Iir_Kind_Overload_List =>
               --  Already resolved.
               raise Internal_Error;
            when Iir_Kind_Psl_Declaration
              | Iir_Kind_Psl_Boolean_Parameter =>
               Decl := Get_Psl_Declaration (Name);
               case Get_Kind (Decl) is
                  when N_Sequence_Declaration =>
                     Res := Create_Node (N_Sequence_Instance);
                  when N_Property_Declaration =>
                     Res := Create_Node (N_Property_Instance);
                  when N_Boolean_Parameter
                    | N_Sequence_Parameter
                    | N_Const_Parameter
                    | N_Property_Parameter =>
                     --  FIXME: create a n_name
                     Free_Node (N);
                     Free_Iir (Expr);
                     return Decl;
                  when others =>
                     Error_Kind ("sem_hdl_expr(2)", Decl);
               end case;
               Set_Location (Res, Get_Location (N));
               Set_Declaration (Res, Decl);
               if Get_Parameter_List (Decl) /= Null_PSL_Node then
                  Error_Msg_Sem (+Res, "no actual for instantiation");
               end if;
               Free_Node (N);
               Free_Iir (Expr);
               return Res;
            when Iir_Kind_Psl_Expression =>
               --  Remove the two bridge nodes: from PSL to HDL and from
               --  HDL to PSL.
               Free_Node (N);
               Res := Get_Psl_Expression (Name);
               Free_Iir (Expr);
               if Name /= Expr then
                  Free_Iir (Name);
               end if;
               return Res;
            when Iir_Kind_Function_Call
              | Iir_Kind_Type_Conversion
              | Iir_Kind_Qualified_Expression
              | Iir_Kind_Indexed_Name
              | Iir_Kind_Slice_Name
              | Iir_Kind_Selected_Element
              | Iir_Kinds_Expression_Attribute =>
               Expr := Name;
            when others =>
               Expr := Name_To_Expression (Expr, Null_Iir);
         end case;
      else
         Expr := Sem_Expr.Sem_Expression_Wildcard
           (Expr, Std_Package.Wildcard_Psl_Boolean_Type);
      end if;

      if Expr = Null_Iir then
         return N;
      end if;
      Expr_Type := Get_Type (Expr);
      if Expr_Type = Null_Iir then
         return N;
      end if;
      Free_Node (N);
      if not Is_Overload_List (Expr_Type)
        and then not Is_Psl_Boolean_Type (Expr_Type)
      then
         if Get_Kind (Expr_Type) /= Iir_Kind_Error then
            Error_Msg_Sem (+Expr, "type of expression must be boolean");
         end if;
         return PSL.Hash.Get_PSL_Node (HDL_Node (Expr), Get_Location (Expr));
      else
         return Convert_Bool (Expr);
      end if;
   end Sem_Hdl_Expr;

   --  Sem a boolean node.
   function Sem_Boolean (Bool : PSL_Node) return PSL_Node
   is
      Res : PSL_Node;
   begin
      case Get_Kind (Bool) is
         when N_HDL_Expr =>
            Res := Sem_Hdl_Expr (Bool);
            case Get_Kind (Res) is
               when N_Sequence_Instance
                 | N_Property_Instance
                 | N_Const_Parameter
                 | N_Sequence_Parameter
                 | N_Property_Parameter
                 | N_Endpoint_Instance =>
                  Error_Msg_Sem (+Res, "boolean expression expected");
               when others =>
                  null;
            end case;
            return Res;
         when N_And_Bool
           | N_Or_Bool =>
            Set_Left (Bool, Sem_Boolean (Get_Left (Bool)));
            Set_Right (Bool, Sem_Boolean (Get_Right (Bool)));
            return Bool;
         when N_Paren_Bool =>
            Set_Boolean (Bool, Sem_Boolean (Get_Boolean (Bool)));
            return Bool;
         when others =>
            Error_Kind ("psl.sem_boolean", Bool);
      end case;
   end Sem_Boolean;

   procedure Sem_Boolean (N : PSL_Node)
   is
      Bool : PSL_Node;
   begin
      Bool := Get_Boolean (N);
      Bool := Sem_Boolean (Bool);
      Set_Boolean (N, Bool);
   end Sem_Boolean;

   --  Used by Sem_Property to rewrite a property logical operator to a
   --  boolean logical operator.
   function Reduce_Logic_Binary_Node (Prop : PSL_Node; Bool_Kind : Nkind)
                                     return PSL_Node
   is
      Res : PSL_Node;
   begin
      Res := Create_Node (Bool_Kind);
      Set_Location (Res, Get_Location (Prop));
      Set_Left (Res, Get_Left (Prop));
      Set_Right (Res, Get_Right (Prop));
      Free_Node (Prop);
      return Res;
   end Reduce_Logic_Binary_Node;

   function Reduce_Logic_Unary_Node (Prop : PSL_Node; Bool_Kind : Nkind)
                                    return PSL_Node
   is
      Res : PSL_Node;
   begin
      Res := Create_Node (Bool_Kind);
      Set_Location (Res, Get_Location (Prop));
      Set_Boolean (Res, Get_Property (Prop));
      Free_Node (Prop);
      return Res;
   end Reduce_Logic_Unary_Node;

   function Sem_Number (N : PSL_Node) return PSL_Node
   is
   begin
      case Get_Kind (N) is
         when N_Inf
           | N_Number =>
            return N;
         when N_HDL_Expr =>
            declare
               N2 : PSL_Node;
               Expr : Iir;
               Ent : Iir;
            begin
               Expr := Get_HDL_Node (N);
               if Get_Kind (Expr) = Iir_Kind_Simple_Name then
                  Sem_Names.Sem_Name (Expr);
                  Ent := Get_Named_Entity (Expr);
                  if Ent /= Null_Iir
                    and then Get_Kind (Ent) = Iir_Kind_Psl_Boolean_Parameter
                    and then (Get_Kind (Get_Psl_Declaration (Ent))
                                = N_Const_Parameter)
                  then
                     return Get_Psl_Declaration (Ent);
                  end if;
               end if;
               Expr := Sem_Integer_Expression (Expr);
               if Expr = Null_Iir then
                  return N;
               end if;
               if In_Parameterized_Decl and then Has_Parameter (Expr) then
                  --  Will be evaluated when instantiated.
                  Set_HDL_Node (N, HDL_Node (Expr));
                  return N;
               end if;
               case Get_Expr_Staticness (Expr) is
                  when Locally =>
                     Expr := Eval_Expr (Expr);
                  when Globally =>
                     --  The value is known once elaborated.
                     null;
                  when others =>
                     Error_Msg_Sem (+Expr, "number must be static");
               end case;
               Set_HDL_Node (N, HDL_Node (Expr));

               if Get_Expr_Staticness (Expr) = Locally then
                  N2 := Build_Number (Expr, N);

                  return N2;
               else
                  return N;
               end if;
            end;

         when others =>
            raise Internal_Error;
      end case;
   end Sem_Number;

   --  Analyze the field Number of N.
   procedure Sem_Number (N : PSL_Node)
   is
      Num : PSL_Node;
   begin
      Num := Get_Number (N);
      if Num /= Null_PSL_Node then
         Num := Sem_Number (Num);
         Set_Number (N, Num);
      end if;
   end Sem_Number;

   procedure Sem_Range (N : PSL_Node)
   is
      B : PSL_Node;
   begin
      B := Get_Low_Bound (N);
      if B /= Null_PSL_Node then
         --  In many cases, the range is optional.
         B := Sem_Number (B);
         Set_Low_Bound (N, B);
      end if;

      B := Get_High_Bound (N);
      if B /= Null_PSL_Node then
         --  In many cases, the high bound is optional.
         B := Sem_Number (B);
         Set_High_Bound (N, B);
      end if;
   end Sem_Range;

   function Sem_Sequence (Seq : PSL_Node) return PSL_Node
   is
      Res : PSL_Node;
      L, R : PSL_Node;
   begin
      case Get_Kind (Seq) is
         when N_Braced_SERE =>
            Res := Sem_Sequence (Get_SERE (Seq));
            Set_SERE (Seq, Res);
            return Seq;
         when N_Clocked_SERE =>
            declare
               Prev_Clock : constant PSL_Node := Current_Clock;
            begin
               Current_Clock := Get_Boolean (Seq);
               Res := Sem_Sequence (Get_SERE (Seq));
               Set_SERE (Seq, Res);
               Sem_Boolean (Seq);
               Current_Clock := Prev_Clock;
               return Seq;
            end;
         when N_Concat_SERE
           | N_Fusion_SERE
           | N_Within_SERE
           | N_Or_Seq
           | N_And_Seq
           | N_Match_And_Seq =>
            L := Sem_Sequence (Get_Left (Seq));
            Set_Left (Seq, L);
            R := Sem_Sequence (Get_Right (Seq));
            Set_Right (Seq, R);
            return Seq;
         when N_Plus_Repeat_Seq =>
            Res := Get_Sequence (Seq);
            if Res /= Null_PSL_Node then
               Res := Sem_Sequence (Res);
               Set_Sequence (Seq, Res);
            end if;
            return Seq;
         when N_Star_Repeat_Seq =>
            Sem_Range (Seq);
            Res := Get_Sequence (Seq);
            if Res /= Null_PSL_Node then
               Res := Sem_Sequence (Res);
               Set_Sequence (Seq, Res);
            end if;
            return Seq;
         when N_Equal_Repeat_Seq
            | N_Goto_Repeat_Seq =>
            Sem_Range (Seq);
            Res := Get_Boolean (Seq);
            if Res /= Null_PSL_Node then
               Res := Sem_Boolean (Res);
               Set_Boolean (Seq, Res);
            end if;
            return Seq;
         when N_And_Bool
            | N_Or_Bool
            | N_Not_Bool
            | N_Paren_Bool =>
            return Sem_Boolean (Seq);
         when N_HDL_Expr =>
            Res := Sem_Hdl_Expr (Seq);
            case Get_Kind (Res) is
               when N_Sequence_Instance
                 | N_Endpoint_Instance
                 | N_Sequence_Parameter
                 | N_Boolean_Parameter
                 | N_Booleans =>
                  null;
               when N_Property_Parameter
                 | N_Const_Parameter =>
                  Error_Msg_Sem
                    (+Res, "parameter not allowed in PSL sequence");
               when N_Property_Instance =>
                  Error_Msg_Sem
                    (+Res, "property instance not allowed in PSL sequence");
               when others =>
                  Error_Kind ("psl.sem_sequence.hdl", Res);
            end case;
            return Res;
         when others =>
            Error_Kind ("psl.sem_sequence", Seq);
      end case;
   end Sem_Sequence;

   function Sem_Property (Prop : PSL_Node; Top : Boolean := False)
                         return PSL_Node;

   --  Extract the clock from PROP.
   procedure Extract_Clock (Prop : in out PSL_Node; Clk : out PSL_Node);

   --  Used by Uses_Forall_Id.
   Searched_Id : Name_Id;
   Searched_Found : Boolean;

   function Search_Forall_Name (Name : Iir) return Iir is
   begin
      if Get_Identifier (Name) = Searched_Id then
         Searched_Found := True;
      end if;
      return Null_Iir;
   end Search_Forall_Name;

   --  Return True iff ID is used in N, a boolean not yet analyzed.
   function Uses_Forall_Id (N : PSL_Node; Id : Name_Id) return Boolean is
   begin
      case Get_Kind (N) is
         when N_HDL_Expr =>
            declare
               Expr : constant Iir := Get_HDL_Node (N);
            begin
               if Get_Kind (Expr) = Iir_Kind_Simple_Name then
                  return Get_Identifier (Expr) = Id;
               end if;
               Searched_Id := Id;
               Searched_Found := False;
               Replace_Names (Expr, Search_Forall_Name'Access);
               return Searched_Found;
            end;
         when N_And_Bool
           | N_Or_Bool =>
            return Uses_Forall_Id (Get_Left (N), Id)
              or else Uses_Forall_Id (Get_Right (N), Id);
         when N_Not_Bool
           | N_Paren_Bool =>
            return Uses_Forall_Id (Get_Boolean (N), Id);
         when others =>
            --  Be conservative.
            return True;
      end case;
   end Uses_Forall_Id;

   --  Expand replicated property PROP.
   function Sem_Forall (Prop : PSL_Node; Top : Boolean) return PSL_Node
   is
      --  The property is copied for each value, so avoid mistakes.
      Max_Copies : constant := 4096;

      Prev_Clock : constant PSL_Node := Current_Clock;
      Id : constant Name_Id := Get_Identifier (Prop);
      Nbr_Copies : Natural;
      Orig : PSL_Node;
      Clk : PSL_Node;
      Res : PSL_Node;

      --  Return False in case of error.
      function Add_Copy (Is_Bool : Boolean; Val : Int64) return Boolean
      is
         Prev_Errors : constant Natural := Nbr_Errors;
         El : PSL_Node;
         N : PSL_Node;
      begin
         Nbr_Copies := Nbr_Copies + 1;
         if Nbr_Copies > Max_Copies then
            Error_Msg_Sem (+Prop, "too many values in the forall value set");
            return False;
         end if;

         --  Note: these variables are modified by inner replicators.
         Forall_Id := Id;
         Forall_Is_Bool := Is_Bool;
         Forall_Value := Val;
         El := PSL.Rewrites.Copy_Unanalyzed (Orig, Copy_Forall_HDL'Access, Id);
         El := Sem_Property (El);

         if Res = Null_PSL_Node then
            Res := El;
         else
            if Get_Psl_Type (Res) = Type_Boolean
              and then Get_Psl_Type (El) = Type_Boolean
            then
               N := Create_Node (N_And_Bool);
            else
               N := Create_Node (N_And_Prop);
            end if;
            Set_Location (N, Get_Location (Prop));
            Set_Left (N, Res);
            Set_Right (N, El);
            Res := N;
         end if;

         --  Report errors only once.
         return Nbr_Errors = Prev_Errors;
      end Add_Copy;

      function Eval_Bound (N : PSL_Node; Val : out Int64) return Boolean
      is
         Expr : Iir;
      begin
         Val := 0;
         Expr := Sem_Integer_Expression (Get_HDL_Node (N));
         if Expr = Null_Iir then
            return False;
         end if;
         if Get_Expr_Staticness (Expr) /= Locally then
            Error_Msg_Sem (+N, "value of forall must be locally static");
            return False;
         end if;
         Expr := Eval_Expr (Expr);
         if Get_Kind (Expr) /= Iir_Kind_Integer_Literal then
            Error_Msg_Sem (+N, "invalid value for forall");
            return False;
         end if;
         Val := Get_Value (Expr);
         return True;
      end Eval_Bound;

      --  Check the clock or the abort condition COND is the same for all the
      --  copies.
      function Is_Common (Cond : PSL_Node) return Boolean
      is
         N : PSL_Node;
      begin
         N := Prop;
         while Get_Kind (N) = N_Forall loop
            if Uses_Forall_Id (Cond, Get_Identifier (N)) then
               return False;
            end if;
            N := Get_Property (N);
         end loop;
         return True;
      end Is_Common;

      Assoc : PSL_Node;
      Rng : PSL_Node;
      Inner : PSL_Node;
      Body_Prop : PSL_Node;
      Child : PSL_Node;
      Always : PSL_Node;
      Abort_Prop : PSL_Node;
      Lo, Hi : Int64;
      Ok : Boolean;
   begin
      Nbr_Copies := 0;
      Res := Null_PSL_Node;

      --  Extract the operators common to all the copies from the body of the
      --  innermost replicator (for them, there is nothing left to extract):
      --    forall i in S: always (P (i) abort B) @C
      --      -->  always ((P (S1) and P (S2) ...) abort B) @C
      --  This is not an optimization: clocks and asynchronous aborts are
      --  handled only at the outermost level of a property.
      Inner := Prop;
      while Get_Kind (Get_Property (Inner)) = N_Forall loop
         Inner := Get_Property (Inner);
      end loop;
      Body_Prop := Get_Property (Inner);

      Extract_Clock (Body_Prop, Clk);
      if Clk /= Null_PSL_Node and then not Is_Common (Clk) then
         Error_Msg_Sem (+Clk, "clock cannot depend on a forall identifier");
         return True_Node;
      end if;

      Always := Null_PSL_Node;
      Abort_Prop := Null_PSL_Node;
      if Get_Kind (Body_Prop) = N_Always then
         Always := Body_Prop;
         Body_Prop := Get_Property (Always);
         Child := Body_Prop;
         while Get_Kind (Child) = N_Paren_Prop loop
            Child := Get_Property (Child);
         end loop;
         case Get_Kind (Child) is
            when N_Abort
              | N_Async_Abort
              | N_Sync_Abort =>
               if Is_Common (Get_Boolean (Child)) then
                  Abort_Prop := Child;
                  Body_Prop := Get_Property (Child);
               elsif Get_Kind (Child) /= N_Sync_Abort then
                  Error_Msg_Sem
                    (+Child,
                     "abort condition cannot depend on a forall identifier");
                  return True_Node;
               end if;
            when others =>
               null;
         end case;
      end if;
      Set_Property (Inner, Body_Prop);
      Orig := Get_Property (Prop);

      if Clk /= Null_PSL_Node then
         Clk := Sem_Boolean (Clk);
         Current_Clock := Clk;
         if not Top then
            Error_Msg_Sem (+Prop, "inner clock event not supported");
         end if;
      end if;

      Assoc := Get_Association_Chain (Prop);
      if Assoc = Null_PSL_Node then
         Ok := Add_Copy (True, 0) and then Add_Copy (True, 1);
      else
         Ok := True;
         while Ok and then Assoc /= Null_PSL_Node loop
            Rng := Get_Actual (Assoc);
            Ok := Eval_Bound (Get_Low_Bound (Rng), Lo);
            Hi := Lo;
            if Ok and then Get_High_Bound (Rng) /= Null_PSL_Node then
               Ok := Eval_Bound (Get_High_Bound (Rng), Hi);
               if Ok and then Hi < Lo then
                  Error_Msg_Sem (+Rng, "empty range in forall value set");
                  Ok := False;
               end if;
            end if;
            while Ok and then Lo <= Hi loop
               Ok := Add_Copy (False, Lo);
               Lo := Lo + 1;
            end loop;
            Assoc := Get_Chain (Assoc);
         end loop;
      end if;

      if Res = Null_PSL_Node then
         --  Always after an error.
         Current_Clock := Prev_Clock;
         return True_Node;
      end if;

      if Abort_Prop /= Null_PSL_Node then
         Set_Property (Abort_Prop, Res);
         Sem_Boolean (Abort_Prop);
         Res := Abort_Prop;
      end if;
      if Always /= Null_PSL_Node then
         Set_Property (Always, Res);
         Res := Always;
      end if;
      Current_Clock := Prev_Clock;

      if Clk /= Null_PSL_Node then
         Rng := Create_Node (N_Clock_Event);
         Set_Location (Rng, Get_Location (Prop));
         Set_Boolean (Rng, Clk);
         Set_Property (Rng, Res);
         Res := Rng;
      end if;
      return Res;
   end Sem_Forall;

   procedure Sem_Property (N : PSL_Node; Top : Boolean := False)
   is
      Prop : PSL_Node;
   begin
      Prop := Get_Property (N);
      Prop := Sem_Property (Prop, Top);
      Set_Property (N, Prop);
   end Sem_Property;

   function Sem_Property (Prop : PSL_Node; Top : Boolean := False)
                         return PSL_Node
   is
      Res : PSL_Node;
   begin
      case Get_Kind (Prop) is
         when N_Braced_SERE
            | N_Clocked_SERE =>
            return Sem_Sequence (Prop);
         when N_Star_Repeat_Seq
            | N_Plus_Repeat_Seq =>
            declare
               Seq : PSL_Node;
            begin
               Sem_Range (Prop);
               Seq := Get_Sequence (Prop);
               if Seq /= Null_PSL_Node then
                  Seq := Sem_Sequence (Seq);
                  Set_Sequence (Prop, Seq);
               end if;
               return Prop;
            end;
         when N_Equal_Repeat_Seq
            | N_Goto_Repeat_Seq =>
            declare
               B : PSL_Node;
            begin
               Sem_Range (Prop);
               B := Get_Boolean (Prop);
               B := Sem_Boolean (B);
               Set_Boolean (Prop, B);
               return Prop;
            end;
         when N_Always
            | N_Never =>
            --  By extension, clock_event is allowed within outermost
            --  always/never.
            Sem_Property (Prop, Top);
            return Prop;
         when N_Eventually
            | N_Strong =>
            Sem_Property (Prop);
            return Prop;
         when N_Clock_Event =>
            declare
               Prev_Clock : constant PSL_Node := Current_Clock;
            begin
               Current_Clock := Get_Boolean (Prop);
               Sem_Property (Prop);
               Sem_Boolean (Prop);
               if not Top then
                  Error_Msg_Sem (+Prop, "inner clock event not supported");
               end if;
               Current_Clock := Prev_Clock;
               return Prop;
            end;
         when N_Abort
            | N_Async_Abort
            | N_Sync_Abort =>
            Sem_Property (Prop);
            Sem_Boolean (Prop);
            return Prop;
         when N_Until
            | N_Before =>
            Res := Sem_Property (Get_Left (Prop));
            Set_Left (Prop, Res);
            Res := Sem_Property (Get_Right (Prop));
            Set_Right (Prop, Res);
            return Prop;
         when N_Log_Imp_Prop
            | N_Log_Equiv_Prop
            | N_And_Prop
            | N_Or_Prop =>
            declare
               L, R : PSL_Node;
            begin
               L := Sem_Property (Get_Left (Prop));
               Set_Left (Prop, L);
               R := Sem_Property (Get_Right (Prop));
               Set_Right (Prop, R);
               if Get_Psl_Type (L) = Type_Boolean
                 and then Get_Psl_Type (R) = Type_Boolean
               then
                  case Get_Kind (Prop) is
                     when N_And_Prop =>
                        return Reduce_Logic_Binary_Node (Prop, N_And_Bool);
                     when N_Or_Prop =>
                        return Reduce_Logic_Binary_Node (Prop, N_Or_Bool);
                     when N_Log_Imp_Prop =>
                        return Reduce_Logic_Binary_Node (Prop, N_Imp_Bool);
                     when N_Log_Equiv_Prop =>
                        return Reduce_Logic_Binary_Node (Prop, N_Equiv_Bool);
                     when others =>
                        Error_Kind ("psl.sem_property(log)", Prop);
                  end case;
               else
                  return Prop;
               end if;
            end;
         when N_Overlap_Imp_Seq
           | N_Imp_Seq =>
            Res := Sem_Sequence (Get_Sequence (Prop));
            Set_Sequence (Prop, Res);
            Sem_Property (Prop);
            return Prop;
         when N_Forall =>
            return Sem_Forall (Prop, Top);
         when N_Paren_Prop =>
            declare
               Op : PSL_Node;
            begin
               Op := Get_Property (Prop);
               Op := Sem_Property (Op);
               Set_Property (Prop, Op);
               if Get_Psl_Type (Op) = Type_Boolean then
                  return Reduce_Logic_Unary_Node (Prop, N_Paren_Bool);
               else
                  return Prop;
               end if;
            end;
         when N_Next =>
            Sem_Number (Prop);
            Sem_Property (Prop);
            return Prop;
         when N_Next_A | N_Next_E =>
            Sem_Range (Prop);
            Sem_Property (Prop);
            return Prop;
         when N_Next_Event =>
            Sem_Number (Prop);
            Sem_Boolean (Prop);
            Sem_Property (Prop);
            return Prop;
         when N_Next_Event_A | N_Next_Event_E =>
            Sem_Range (Prop);
            Sem_Boolean (Prop);
            Sem_Property (Prop);
            return Prop;
         when N_HDL_Expr =>
            Res := Sem_Hdl_Expr (Prop);
            if Get_Kind (Res) = N_Const_Parameter then
               Error_Msg_Sem (+Res, "property expected");
            end if;
            if not Top and then Get_Kind (Res) = N_Property_Instance then
               declare
                  Decl : constant PSL_Node := Get_Declaration (Res);
               begin
                  if Decl /= Null_PSL_Node
                    and then Get_Global_Clock (Decl) /= Null_PSL_Node
                  then
                     Error_Msg_Sem
                       (+Prop, "property instance already has a clock");
                  end if;
               end;
            end if;
            return Res;
         when others =>
            Error_Kind ("psl.sem_property", Prop);
      end case;
   end Sem_Property;

   procedure Extract_Clock (Prop : in out PSL_Node; Clk : out PSL_Node)
   is
      Child : PSL_Node;
   begin
      Clk := Null_PSL_Node;
      case Get_Kind (Prop) is
         when N_Clock_Event =>
            Clk := Get_Boolean (Prop);
            Prop := Get_Property (Prop);
         when N_Clocked_SERE =>
            Clk := Get_Boolean (Prop);
            Prop := Get_SERE (Prop);
         when N_Always
           | N_Never =>
            Child := Get_Property (Prop);
            if Get_Kind (Child) = N_Clock_Event then
               Set_Property (Prop, Get_Property (Child));
               Clk := Get_Boolean (Child);
            elsif Get_Kind (Child) = N_Clocked_SERE then
               Clk := Get_Boolean (Child);
               Set_Property (Prop, Get_SERE (Child));
            end if;
         when N_Property_Instance =>
            Child := Get_Declaration (Prop);
            Clk := Get_Global_Clock (Child);
         when others =>
            null;
      end case;
   end Extract_Clock;

   --  Assign Current_Clock, so that inner expression can check if the are
   --  clocked.
   --  This is different from Sem_Psl_Directive_Clock which is called after
   --  analysis of the expression.
   procedure Set_Current_Clock is
   begin
      if Current_Psl_Default_Clock /= Null_Iir then
         Current_Clock := Get_Psl_Boolean (Current_Psl_Default_Clock);
      else
         Current_Clock := Null_PSL_Node;
      end if;
   end Set_Current_Clock;

   --  Sem a property/sequence/endpoint declaration.
   procedure Sem_Psl_Declaration (Stmt : Iir)
   is
      use Sem_Scopes;
      Decl : constant PSL_Node := Get_Psl_Declaration (Stmt);
      Prop : PSL_Node;
      Clk : PSL_Node;
      Formal : PSL_Node;
      El : Iir;
   begin
      Sem_Scopes.Add_Name (Stmt);
      Xref_Decl (Stmt);

      Open_Declarative_Region;

      Set_Current_Clock;

      --  Make formal parameters visible.
      Formal := Get_Parameter_List (Decl);
      while Formal /= Null_PSL_Node loop
         if Get_Kind (Formal) = N_Boolean_Parameter then
            El := Create_Iir (Iir_Kind_Psl_Boolean_Parameter);
            Set_Type (El, Std_Package.Boolean_Type_Definition);
            Set_Expr_Staticness (El, None);
         elsif Get_Kind (Formal) = N_Const_Parameter then
            --  Also an expression.
            El := Create_Iir (Iir_Kind_Psl_Boolean_Parameter);
            Set_Type (El, Std_Package.Integer_Subtype_Definition);
            Set_Expr_Staticness (El, None);
         else
            El := Create_Iir (Iir_Kind_Psl_Declaration);
         end if;
         Set_Location (El, Get_Location (Formal));
         Set_Identifier (El, Get_Identifier (Formal));
         Set_Psl_Declaration (El, Formal);

         Sem_Scopes.Add_Name (El);
         Xref_Decl (El);
         Set_Visible_Flag (El, True);

         Formal := Get_Chain (Formal);
      end loop;

      In_Parameterized_Decl := Get_Parameter_List (Decl) /= Null_PSL_Node;

      case Get_Kind (Decl) is
         when N_Property_Declaration =>
            --  FIXME: sem formal list
            Prop := Get_Property (Decl);
            Prop := Sem_Property (Prop, True);
            Extract_Clock (Prop, Clk);
            Set_Property (Decl, Prop);
            Set_Global_Clock (Decl, Clk);
            --  Check simple subset restrictions.
            PSL.Subsets.Check_Simple (Prop);
         when N_Sequence_Declaration
           | N_Endpoint_Declaration =>
            --  FIXME: sem formal list, do not allow property parameter.
            Prop := Get_Sequence (Decl);
            Prop := Sem_Sequence (Prop);
            Set_Sequence (Decl, Prop);
            PSL.Subsets.Check_Simple (Prop);
         when others =>
            Error_Kind ("sem_psl_declaration", Decl);
      end case;
      In_Parameterized_Decl := False;
      if Errorout.Nbr_Errors = 0 then
         Set_Elab_Flag (Decl, PSL.Rewrites.Need_Elaboration (Prop));
         if Get_Elab_Flag (Decl)
           and then Get_Kind (Decl) = N_Endpoint_Declaration
         then
            Error_Msg_Sem
              (+Stmt, "numbers in an endpoint must be locally static");
         end if;
      end if;
      Set_Visible_Flag (Stmt, True);

      Close_Declarative_Region;

      Current_Clock := Null_PSL_Node;
   end Sem_Psl_Declaration;

   procedure Sem_Psl_Endpoint_Declaration (Stmt : Iir)
   is
      Decl : constant PSL_Node := Get_Psl_Declaration (Stmt);
      Prop : PSL_Node;
   begin
      Sem_Scopes.Add_Name (Stmt);
      Xref_Decl (Stmt);

      Set_Current_Clock;

      pragma Assert (Get_Parameter_List (Decl) = Null_PSL_Node);
      pragma Assert (Get_Kind (Decl) = N_Endpoint_Declaration);

      Prop := Get_Sequence (Decl);
      Prop := Sem_Sequence (Prop);
      Sem_Psl_Directive_Clock (Stmt, Prop);
      Set_Sequence (Decl, Prop);

      PSL.Subsets.Check_Simple (Prop);

      if Errorout.Nbr_Errors = 0
        and then PSL.Rewrites.Need_Elaboration (Prop)
      then
         Error_Msg_Sem
           (+Stmt, "numbers in an endpoint must be locally static");
      end if;

      --  Endpoints are considered as an HDL declaration and must have a
      --  type.
      Set_Type (Stmt, Vhdl.Std_Package.Boolean_Type_Definition);
      Set_Expr_Staticness (Stmt, None);

      Set_Visible_Flag (Stmt, True);

      Current_Clock := Null_PSL_Node;
   end Sem_Psl_Endpoint_Declaration;

   function Rewrite_As_Boolean_Expression (Prop : PSL_Node) return Iir
   is
      function Rewrite_Dyadic_Operator
        (Expr : PSL_Node; Kind : Iir_Kind) return Iir
      is
         Res : Iir;
      begin
         Res := Create_Iir (Kind);
         Set_Location (Res, Get_Location (Expr));
         Set_Left (Res, Rewrite_As_Boolean_Expression (Get_Left (Expr)));
         Set_Right (Res, Rewrite_As_Boolean_Expression (Get_Right (Expr)));
         return Res;
      end Rewrite_Dyadic_Operator;

      function Rewrite_Monadic_Operator
        (Expr : PSL_Node; Kind : Iir_Kind) return Iir
      is
         Res : Iir;
      begin
         Res := Create_Iir (Kind);
         Set_Location (Res, Get_Location (Expr));
         Set_Operand (Res, Rewrite_As_Boolean_Expression (Get_Boolean (Expr)));
         return Res;
      end Rewrite_Monadic_Operator;
   begin
      case Get_Kind (Prop) is
         when N_HDL_Expr
           | N_HDL_Bool =>
            return Get_HDL_Node (Prop);
         when N_And_Bool =>
            return Rewrite_Dyadic_Operator (Prop, Iir_Kind_And_Operator);
         when N_Or_Bool =>
            return Rewrite_Dyadic_Operator (Prop, Iir_Kind_Or_Operator);
         when N_Not_Bool =>
            return Rewrite_Monadic_Operator (Prop, Iir_Kind_Not_Operator);
         when N_Paren_Bool =>
            declare
               Expr : constant PSL_Node := Get_Boolean (Prop);
               Hexpr : Iir;
               Res : Iir;
            begin
               Res := Create_Iir (Iir_Kind_Parenthesis_Expression);
               Set_Location (Res, Get_Location (Prop));
               case Get_Kind (Expr) is
                  when N_HDL_Expr
                    | N_HDL_Bool =>
                     Hexpr := Get_HDL_Node (Expr);
                     Set_Expression (Res, Hexpr);
                     Set_Type (Res, Get_Type (Hexpr));
                  when others =>
                     Hexpr := Rewrite_As_Boolean_Expression (Expr);
                     Set_Expression (Res, Hexpr);
               end case;
               return Res;
            end;
         when others =>
            Error_Kind ("rewrite_as_boolean_expression", Prop);
      end case;
   end Rewrite_As_Boolean_Expression;

   function Rewrite_As_Concurrent_Assertion (Stmt : Iir) return Iir
   is
      Res : Iir;
      Cond : Iir;
   begin
      Res := Create_Iir (Iir_Kind_Concurrent_Assertion_Statement);
      Set_Location (Res, Get_Location (Stmt));

      Cond := Rewrite_As_Boolean_Expression (Get_Psl_Property (Stmt));
      if Get_Type (Cond) = Null_Iir then
         Cond := Sem_Expr.Sem_Condition (Cond);
      else
         Cond := Sem_Expr.Sem_Condition_Pass2 (Cond);
      end if;
      Cond := Eval_Expr_If_Static (Cond);

      Set_Assertion_Condition (Res, Cond);
      Set_Label (Res, Get_Label (Stmt));
      Set_Severity_Expression (Res, Get_Severity_Expression (Stmt));
      Set_Report_Expression (Res, Get_Report_Expression (Stmt));
      Set_Postponed_Flag (Res, Get_Postponed_Flag (Stmt));

      Set_Parent (Res, Get_Parent (Stmt));
      Set_Chain (Res, Get_Chain (Stmt));
      return Res;
   end Rewrite_As_Concurrent_Assertion;

   --  Return True iff EXPR is a boolean expression.
   function Is_Boolean_Assertion (Expr : PSL_Node) return Boolean is
   begin
      case Get_Kind (Expr) is
         when N_HDL_Expr
           | N_HDL_Bool =>
            return True;
         when N_And_Bool | N_Or_Bool | N_Not_Bool | N_Paren_Bool =>
            return True;
         when others =>
            return False;
      end case;
   end Is_Boolean_Assertion;

   --  Return True iff PROP depends only on the current values, so that it
   --  doesn't need a clock.
   function Is_Unclocked_Property (Prop : PSL_Node) return Boolean is
   begin
      case Get_Kind (Prop) is
         when N_HDL_Expr
           | N_HDL_Bool
           | N_Not_Bool
           | N_And_Bool
           | N_Or_Bool
           | N_Imp_Bool
           | N_Equiv_Bool
           | N_Paren_Bool
           | N_True
           | N_False =>
            return True;
         when N_Always
           | N_Never
           | N_Paren_Prop =>
            return Is_Unclocked_Property (Get_Property (Prop));
         when N_Braced_SERE =>
            return Is_Unclocked_Property (Get_SERE (Prop));
         when others =>
            return False;
      end case;
   end Is_Unclocked_Property;

   procedure Sem_Psl_Directive_Clock (Stmt : Iir; Prop : in out PSL_Node)
   is
      Clk : PSL_Node;
      Res : PSL_Node;
   begin
      Extract_Clock (Prop, Clk);
      if Clk = Null_PSL_Node then
         if Current_Psl_Default_Clock = Null_Iir then
            if Is_Unclocked_Property (Prop) then
               --  Combinational property: always check it.
               Clk := True_Node;
               if Get_Kind (Prop) not in N_Always | N_Never | N_Braced_SERE
               then
                  Res := Create_Node (N_Always);
                  Set_Location (Res, Get_Location (Prop));
                  Set_Property (Res, Prop);
                  Prop := Res;
               end if;
            else
               Error_Msg_Sem (+Stmt, "no clock for PSL directive");
               Clk := Null_PSL_Node;
            end if;
         else
            Clk := Current_Clock;
         end if;
      end if;
      Set_PSL_Clock (Stmt, Clk);
   end Sem_Psl_Directive_Clock;

   function Sem_Psl_Assert_Directive
     (Stmt : Iir; Can_Rewrite : Boolean) return Iir
   is
      Prop : PSL_Node;
      Res : Iir;
   begin
      pragma Assert (Get_Kind (Stmt) = Iir_Kind_Psl_Assert_Directive);

      --  Sem report and severity expressions.
      Sem_Report_Statement (Stmt);

      Set_Current_Clock;

      Has_Clocked_Builtin := False;
      Prop := Get_Psl_Property (Stmt);
      Prop := Sem_Property (Prop, True);
      Set_Psl_Property (Stmt, Prop);

      if Can_Rewrite
        and then Is_Boolean_Assertion (Prop)
        and then not Has_Clocked_Builtin
      then
         --  This is a simple assertion.  Convert to a non-PSL statement, as
         --  the handling is simpler (and the assertion doesn't need a clock).
         Res := Rewrite_As_Concurrent_Assertion (Stmt);
         if Flag_Gather_Comments then
            Replace_Comments_Node_Sorted (Stmt, Res);
         end if;
         Free_Iir (Stmt);
         return Res;
      end if;

      if Get_Postponed_Flag (Stmt) then
         Error_Msg_Sem (+Stmt, "PSL assertions cannot be postponed");
         Set_Postponed_Flag (Stmt, False);
      end if;

      --  Properties must be clocked.
      Sem_Psl_Directive_Clock (Stmt, Prop);
      Set_Psl_Property (Stmt, Prop);

      --  Check simple subset restrictions.
      PSL.Subsets.Check_Simple (Prop);

      Current_Clock := Null_PSL_Node;

      return Stmt;
   end Sem_Psl_Assert_Directive;

   procedure Sem_Psl_Assume_Directive (Stmt : Iir)
   is
      Prop : PSL_Node;
   begin
      Set_Current_Clock;

      Prop := Get_Psl_Property (Stmt);
      Prop := Sem_Property (Prop, True);
      Set_Psl_Property (Stmt, Prop);

      --  Properties must be clocked.
      Sem_Psl_Directive_Clock (Stmt, Prop);
      Set_Psl_Property (Stmt, Prop);

      --  Check simple subset restrictions.
      PSL.Subsets.Check_Simple (Prop);

      Current_Clock := Null_PSL_Node;
   end Sem_Psl_Assume_Directive;

   procedure Sem_Psl_Sequence (Stmt : Iir)
   is
      Seq : PSL_Node;
   begin
      Seq := Get_Psl_Sequence (Stmt);
      Seq := Sem_Sequence (Seq);

      --  Expect a pure sequence.
      case Get_Kind (Seq) is
         when N_Sequence_Instance
           |  N_Star_Repeat_Seq
           |  N_Goto_Repeat_Seq
           |  N_Plus_Repeat_Seq
           |  N_Equal_Repeat_Seq
           |  N_Braced_SERE
           |  N_Clocked_SERE =>
            null;
         when others =>
            Error_Msg_Sem (+Seq, "sequence expected here");
      end case;

      --  Properties must be clocked.
      Sem_Psl_Directive_Clock (Stmt, Seq);
      Set_Psl_Sequence (Stmt, Seq);

      --  Check simple subset restrictions.
      PSL.Subsets.Check_Simple (Seq);
   end Sem_Psl_Sequence;

   procedure Sem_Psl_Cover_Directive (Stmt : Iir) is
   begin
      Sem_Report_Expression (Stmt);

      Set_Current_Clock;

      Sem_Psl_Sequence (Stmt);

      Current_Clock := Null_PSL_Node;
   end Sem_Psl_Cover_Directive;

   procedure Sem_Psl_Restrict_Directive (Stmt : Iir) is
   begin
      Set_Current_Clock;

      Sem_Psl_Sequence (Stmt);

      Current_Clock := Null_PSL_Node;
   end Sem_Psl_Restrict_Directive;

   procedure Sem_Psl_Default_Clock (Stmt : Iir)
   is
      Expr : PSL_Node;
   begin
      if Current_Psl_Default_Clock /= Null_Iir
        and then Get_Parent (Current_Psl_Default_Clock) = Get_Parent (Stmt)
      then
         Report_Start_Group;
         Error_Msg_Sem
           (+Stmt, "redeclaration of PSL default clock in the same region");
         Error_Msg_Sem
           (+Current_Psl_Default_Clock,
            " (previous default clock declaration)");
         Report_End_Group;
      end if;
      Expr := Sem_Boolean (Get_Psl_Boolean (Stmt));
      Expr := PSL.Rewrites.Rewrite_Boolean (Expr);
      Set_Psl_Boolean (Stmt, Expr);
      Current_Psl_Default_Clock := Stmt;
   end Sem_Psl_Default_Clock;

   procedure Sem_Psl_Inherit_Spec (Item : Iir)
   is
      Name : Iir;
      Unit : Iir;
   begin
      --  Resolve name
      Name := Get_Name (Item);
      if Get_Kind (Name) = Iir_Kind_Simple_Name then
         Unit := Sem_Lib.Load_Primary_Unit
           (Libraries.Work_Library, Get_Identifier (Name), Item);
         if Unit = Null_Iir then
            Error_Msg_Sem (+Name, "unit %n was not analyzed", +Name);
            return;
         end if;
         Unit := Get_Library_Unit (Unit);
         Set_Named_Entity (Name, Unit);
      elsif Get_Kind (Name) not in Iir_Kinds_Denoting_Name then
         Error_Msg_Sem (+Name, "name of a verification unit expected");
         return;
      else
         Name := Sem_Names.Sem_Denoting_Name (Name);
         Unit := Get_Named_Entity (Name);
      end if;

      if Get_Kind (Unit) not in Iir_Kinds_Verification_Unit then
         Error_Msg_Sem (+Name, "%n must denote a verification unit", +Name);
         Set_Named_Entity (Name, Null_Iir);
         return;
      end if;

      --  Add items.
      Sem_Scopes.Add_Inherit_Spec (Item);
   end Sem_Psl_Inherit_Spec;

   function Sem_Psl_Instance_Name (Name : Iir) return Iir
   is
      Prefix : constant Iir := Get_Prefix (Name);
      Ent : constant Iir := Get_Named_Entity (Prefix);
      Decl : constant PSL_Node := Get_Psl_Declaration (Ent);
      Formal : PSL_Node;
      Assoc : Iir;
      Res : PSL_Node;
      Last_Assoc : PSL_Node;
      Assoc2 : PSL_Node;
      Actual : Iir;
      Psl_Actual : PSL_Node;
      Res2 : Iir;
   begin
      pragma Assert (Get_Kind (Ent) = Iir_Kind_Psl_Declaration
                       or Get_Kind (Ent) = Iir_Kind_Psl_Endpoint_Declaration);
      case Get_Kind (Decl) is
         when N_Property_Declaration =>
            Res := Create_Node (N_Property_Instance);
         when N_Sequence_Declaration =>
            Res := Create_Node (N_Sequence_Instance);
         when N_Endpoint_Declaration =>
            Res := Create_Node (N_Endpoint_Instance);
         when others =>
            Error_Msg_Sem (+Name, "can only instantiate a psl declaration");
            return Null_Iir;
      end case;
      Set_Declaration (Res, Decl);
      Set_Location (Res, Get_Location (Name));
      Formal := Get_Parameter_List (Decl);
      Assoc := Get_Association_Chain (Name);
      Last_Assoc := Null_PSL_Node;

      while Formal /= Null_PSL_Node loop
         if Assoc = Null_Iir then
            Error_Msg_Sem (+Name, "not enough association");
            exit;
         end if;
         Psl_Actual := Null_PSL_Node;
         if Get_Kind (Assoc) /= Iir_Kind_Association_Element_By_Expression then
            Error_Msg_Sem
              (+Assoc, "open or individual association not allowed");
         elsif Get_Formal (Assoc) /= Null_Iir then
            Error_Msg_Sem (+Assoc, "named association not allowed in psl");
         else
            --  FIXME: only VHDL expressions are parsed.  So the actual for a
            --  sequence or a property is either a boolean expression or the
            --  name of a declaration.
            Actual := Get_Actual (Assoc);
            Psl_Actual := Create_Node (N_HDL_Expr);
            Set_Location (Psl_Actual, Get_Location (Actual));
            Set_HDL_Node (Psl_Actual, HDL_Node (Actual));
            case Get_Kind (Formal) is
               when N_Boolean_Parameter =>
                  if Get_In_HDL_Flag (Formal) then
                     --  The parameter is used within an HDL expression, so
                     --  the actual must be a true HDL boolean.  A bit or a
                     --  std_ulogic is converted by the condition operator.
                     Actual := Sem_Expr.Sem_Condition (Actual);
                     if Actual /= Null_Iir then
                        if In_Parameterized_Decl
                          and then Has_Parameter (Actual)
                        then
                           null;
                        end if;
                        Psl_Actual := PSL.Hash.Get_PSL_Node
                          (HDL_Node (Actual), Get_Location (Actual));
                     end if;
                  else
                     Psl_Actual := Sem_Boolean (Psl_Actual);
                  end if;
               when N_Const_Parameter =>
                  Psl_Actual := Sem_Number (Psl_Actual);
               when N_Sequence_Parameter =>
                  Psl_Actual := Sem_Sequence (Psl_Actual);
               when N_Property_Parameter =>
                  Psl_Actual := Sem_Property (Psl_Actual);
               when others =>
                  Error_Kind ("sem_psl_instance_name", Formal);
            end case;
         end if;

         Assoc2 := Create_Node (N_Actual);
         Set_Location (Assoc2, Get_Location (Assoc));
         Set_Formal (Assoc2, Formal);
         Set_Actual (Assoc2, Psl_Actual);
         if Last_Assoc = Null_PSL_Node then
            Set_Association_Chain (Res, Assoc2);
         else
            Set_Chain (Last_Assoc, Assoc2);
         end if;
         Last_Assoc := Assoc2;

         Formal := Get_Chain (Formal);
         Assoc := Get_Chain (Assoc);
      end loop;
      if Assoc /= Null_Iir then
         Error_Msg_Sem (+Name, "too many association");
      end if;

      Res2 := Create_Iir (Iir_Kind_Psl_Expression);
      Set_Psl_Expression (Res2, Res);
      Location_Copy (Res2, Name);
      return Res2;
   end Sem_Psl_Instance_Name;

   --  Called by sem_names to analyze a psl name.
   function Sem_Psl_Name (Name : Iir) return Iir is
   begin
      case Get_Kind (Name) is
         when Iir_Kind_Parenthesis_Name =>
            return Sem_Psl_Instance_Name (Name);
         when others =>
            Error_Kind ("sem_psl_name", Name);
      end case;
   end Sem_Psl_Name;

   procedure Sem_Hierarchical_Name (Hier_Name : Iir; Unit : Iir)
   is
      Entity_Name : Iir;
      Design_Entity : Iir;
      Lib_Entity : Iir;
      Arch_Name : Iir;
      Arch : Iir;
      Library : Iir_Library_Declaration;
   begin
      Entity_Name := Get_Entity_Name (Hier_Name);

      Library := Get_Library (Get_Design_File (Get_Design_Unit (Unit)));

      Design_Entity := Sem_Lib.Load_Primary_Unit
        (Library, Get_Identifier (Entity_Name), Entity_Name);
      if Design_Entity = Null_Iir then
         Error_Msg_Sem (+Entity_Name,
                        "entity %n was not analysed", +Entity_Name);
         return;
      end if;
      Lib_Entity := Get_Library_Unit (Design_Entity);

      if Get_Kind (Lib_Entity) /= Iir_Kind_Entity_Declaration then
         Error_Msg_Sem (+Entity_Name,
                        "name %i does not denote an entity", +Entity_Name);
         return;
      end if;

      Set_Named_Entity (Entity_Name, Lib_Entity);
      Xrefs.Xref_Ref (Entity_Name, Lib_Entity);

      Arch_Name := Get_Architecture (Hier_Name);
      if Arch_Name /= Null_Iir then
         Arch := Sem_Lib.Load_Secondary_Unit
           (Design_Entity, Get_Identifier (Arch_Name), Arch_Name);
         if Arch = Null_Iir then
            --  It will probably be difficult to analyze the unit, as
            --  the names from the architecture couldn't be visible.
            Error_Msg_Sem (+Arch_Name,
              "cannot find architecture %i of entity %i",
              (+Arch_Name, + Entity_Name));
            return;
         end if;
         Set_Named_Entity (Arch_Name, Get_Library_Unit (Arch));
      end if;
   end Sem_Hierarchical_Name;

   procedure Sem_Psl_Verification_Unit (Unit : Iir)
   is
      use Vhdl.Sem_Decls;

      Hier_Name : constant Iir := Get_Hierarchical_Name (Unit);
      Implicit : Implicit_Declaration_Type;
      Entity : Iir;
      Arch : Iir;
      Item : Iir;
      Prev_Item : Iir;
      Attr_Spec_Chain : Iir;
   begin
      if Hier_Name /= Null_Iir then
         --  Hierarchical name is optional.
         --  If the unit is not bound, the names are not bound too.
         Sem_Hierarchical_Name (Hier_Name, Unit);

         --  Import declarations.
         Entity := Get_Entity_Name (Hier_Name);
         if Entity = Null_Iir then
            return;
         end if;
         Entity := Get_Named_Entity (Entity);
         if Entity = Null_Iir then
            return;
         end if;

         Arch := Get_Architecture (Hier_Name);
         if Arch /= Null_Iir then
            Arch := Get_Named_Entity (Arch);
            if Arch = Null_Iir then
               return;
            end if;
         end if;

         Sem_Scopes.Add_Context_Clauses (Get_Design_Unit (Entity));
      else
         Entity := Null_Iir;
         Arch := Null_Iir;
      end if;

      Sem_Scopes.Open_Declarative_Region;

      if Entity /= Null_Iir then
         Set_Is_Within_Flag (Entity, True);
         Sem_Scopes.Add_Entity_Declarations (Entity);

         if Arch /= Null_Iir then
            Sem_Scopes.Open_Scope_Extension;
            Sem_Scopes.Extend_Scope_Of_Block_Declarations (Arch);
         end if;
      end if;

      Push_Signals_Declarative_Part (Implicit, Unit);

      Item := Get_Vunit_Item_Chain (Unit);
      while Item /= Null_Iir loop
         case Get_Kind (Item) is
            when Iir_Kind_Psl_Assert_Directive
               | Iir_Kind_Psl_Assume_Directive
               | Iir_Kind_Psl_Restrict_Directive
               | Iir_Kind_Psl_Cover_Directive
               | Iir_Kinds_Concurrent_Signal_Assignment
               | Iir_Kinds_Process_Statement
               | Iir_Kinds_Generate_Statement
               | Iir_Kind_Block_Statement
               | Iir_Kind_Concurrent_Procedure_Call_Statement
               | Iir_Kind_Component_Instantiation_Statement =>
               declare
                  Label : constant Name_Id := Get_Label (Item);
               begin
                  if Label /= Null_Identifier then
                     Sem_Scopes.Add_Name (Item);
                     Sem_Scopes.Name_Visible (Item);
                     Xref_Decl (Item);
                  end if;
               end;
            when Iir_Kind_PSL_Inherit_Spec =>
               null;
            when Iir_Kind_Psl_Declaration
               | Iir_Kind_Psl_Default_Clock =>
               null;
            when Iir_Kind_Signal_Declaration
               | Iir_Kind_Constant_Declaration
               | Iir_Kind_Type_Declaration
               | Iir_Kind_Subtype_Declaration
               | Iir_Kind_Anonymous_Type_Declaration
               | Iir_Kind_Function_Declaration
               | Iir_Kind_Procedure_Declaration
               | Iir_Kind_Function_Body
               | Iir_Kind_Procedure_Body
               | Iir_Kind_Attribute_Declaration
               | Iir_Kind_Attribute_Specification
               | Iir_Kind_Object_Alias_Declaration
               | Iir_Kind_Non_Object_Alias_Declaration =>
               null;
            when others =>
               Error_Kind ("sem_psl_verification_unit(1)", Item);
         end case;
         Item := Get_Chain (Item);
      end loop;

      Attr_Spec_Chain := Null_Iir;
      Prev_Item := Null_Iir;
      Item := Get_Vunit_Item_Chain (Unit);
      while Item /= Null_Iir loop
         case Get_Kind (Item) is
            when Iir_Kind_Use_Clause =>
               Sem.Sem_Use_Clause (Item);
            when Iir_Kind_PSL_Inherit_Spec =>
               Sem_Psl_Inherit_Spec (Item);
            when Iir_Kind_Psl_Default_Clock =>
               Sem_Psl_Default_Clock (Item);
            when Iir_Kind_Psl_Assert_Directive =>
               Item := Sem_Psl_Assert_Directive (Item, False);
            when Iir_Kind_Psl_Assume_Directive =>
               Sem_Psl_Assume_Directive (Item);
            when Iir_Kind_Psl_Restrict_Directive =>
               Sem_Psl_Restrict_Directive (Item);
            when Iir_Kind_Psl_Cover_Directive =>
               Sem_Psl_Cover_Directive (Item);
            when Iir_Kind_Psl_Declaration =>
               Sem_Psl_Declaration (Item);
            when Iir_Kind_Signal_Declaration
               | Iir_Kind_Constant_Declaration
               | Iir_Kind_Type_Declaration
               | Iir_Kind_Subtype_Declaration
               | Iir_Kind_Anonymous_Type_Declaration
               | Iir_Kind_Function_Declaration
               | Iir_Kind_Procedure_Declaration
               | Iir_Kind_Function_Body
               | Iir_Kind_Procedure_Body
               | Iir_Kind_Attribute_Declaration
               | Iir_Kind_Attribute_Specification
               | Iir_Kind_Object_Alias_Declaration
               | Iir_Kind_Non_Object_Alias_Declaration =>
               Sem_Decls.Sem_Declaration
                 (Item, Prev_Item, False, Attr_Spec_Chain);
            when Iir_Kinds_Concurrent_Signal_Assignment
               | Iir_Kinds_Process_Statement
               | Iir_Kinds_Generate_Statement
               | Iir_Kind_Block_Statement
               | Iir_Kind_Concurrent_Procedure_Call_Statement
               | Iir_Kind_Component_Instantiation_Statement =>
               Sem_Stmts.Sem_Concurrent_Statement (Item, False);
            when others =>
               Error_Kind ("sem_psl_verification_unit", Item);
         end case;

         if Prev_Item = Null_Iir then
            Set_Vunit_Item_Chain (Unit, Item);
         else
            Set_Chain (Prev_Item, Item);
         end if;
         Prev_Item := Item;
         Item := Get_Chain (Item);
      end loop;

      Pop_Signals_Declarative_Part (Implicit);

      if Arch /= Null_Iir then
         Sem_Scopes.Close_Scope_Extension;
      end if;

      Sem_Scopes.Close_Declarative_Region;
      if Entity /= Null_Iir then
         Set_Is_Within_Flag (Entity, False);
      end if;
   end Sem_Psl_Verification_Unit;

begin
   PSL.Rewrites.Copy_HDL_Actual := Copy_HDL_Actual'Access;
   PSL.Rewrites.Is_Elab_Number := Is_Elab_Number'Access;
end Vhdl.Sem_Psl;
