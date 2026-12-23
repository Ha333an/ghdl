library ieee;
use ieee.std_logic_1164.all;

entity bool1 is
  generic (g : natural := 3);
  port (clk, a, b : std_logic; n : natural);
end;

architecture behav of bool1 is
begin
  default clock is rising_edge (clk);
  property p1 (boolean x; boolean y) is always ((x xor y) -> next (not y));
  a1 : assert p1 (a, b);
  a2 : assert p1 (a and b, b = '1');
end behav;
