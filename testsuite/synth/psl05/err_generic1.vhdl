library ieee;
use ieee.std_logic_1164.all;

entity err_generic1 is
  generic (g : natural := 3);
  port (clk, a, b : std_logic; n : natural);
end;

architecture behav of err_generic1 is
begin
  default clock is rising_edge (clk);
  a1 : assert always (a = '1' -> next[g - 5] (b = '1'));
end behav;
