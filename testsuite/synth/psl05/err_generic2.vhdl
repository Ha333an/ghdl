library ieee;
use ieee.std_logic_1164.all;

entity err_generic2 is
  generic (g : natural := 3);
  port (clk, a, b : std_logic; n : natural);
end;

architecture behav of err_generic2 is
begin
  default clock is rising_edge (clk);
  a1 : assert always (a = '1' -> next[n] (b = '1'));
end behav;
