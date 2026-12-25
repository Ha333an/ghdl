library ieee; use ieee.std_logic_1164.all;
entity e14 is port (clk, a : std_logic); end;
architecture behav of e14 is
begin
  default clock is rising_edge (clk);
  a1 : assert always a;
  --  A1 is not an expression.
  a2 : assert always {not a; a} |-> rose (a1);
end;
