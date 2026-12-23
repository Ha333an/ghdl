with Types; use Types;
with PSL.Nodes; use PSL.Nodes;

package PSL.Rewrites is
   function Rewrite_Boolean (N : Node) return Node;
   function Rewrite_SERE (N : Node) return Node;
   function Rewrite_Property (N : Node) return Node;
   procedure Rewrite_Unit (N : Node);

   --  Copy an HDL node (N_HDL_Expr or N_HDL_Bool).
   type Copy_HDL_Acc is access function (N : Node) return Node;

   --  Used when a declaration with parameters is instantiated: return N if
   --  there are no parameters in the HDL expression of N, or a copy of N with
   --  the parameters replaced by their current actual.
   --  Set by the HDL analyzer.
   Copy_HDL_Actual : Copy_HDL_Acc;

   --  Deep copy of N, which must not have been analyzed.  ID is the
   --  identifier replaced by COPY_HDL, it cannot be redefined within N.
   function Copy_Unanalyzed
     (N : Node; Copy_HDL : Copy_HDL_Acc; Id : Name_Id) return Node;

   --  Return True iff the number N (an N_HDL_Expr) is not yet known.  Must
   --  return False if N is not a number.
   --  Set by the HDL analyzer.
   type Is_Elab_Number_Acc is access function (N : Node) return Boolean;
   Is_Elab_Number : Is_Elab_Number_Acc;

   --  Return True iff N, which must be analyzed but not rewritten, depends
   --  on numbers that are known only once the design is elaborated.  In that
   --  case N cannot be rewritten: Copy_Elaborated must be used for each
   --  instance.
   function Need_Elaboration (N : Node) return Boolean;

   --  Return the value (an N_Number) of a number.  Not null only while the
   --  copy of an elaborated property is being rewritten.
   Eval_HDL_Number : Copy_HDL_Acc := null;

   --  Deep copy of N, with the numbers evaluated by Eval_HDL_Number.
   function Copy_Elaborated (N : Node) return Node;
end PSL.Rewrites;
