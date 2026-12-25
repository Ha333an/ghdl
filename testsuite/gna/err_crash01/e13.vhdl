entity e13 is end;
architecture behav of e13 is
begin
  --  The parameter is not an expression.
  assert false severity severity_level'val (e13);
end;
