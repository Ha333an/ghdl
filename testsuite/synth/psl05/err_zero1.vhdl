library ieee;
use ieee.std_logic_1164.all;

entity err_zero1 is
  generic (g : natural := 3);
  port (clk, a, b : std_logic; n : natural);
end;

architecture behav of err_zero1 is
begin
  default clock is rising_edge (clk);
  a1 : assert always (a = '1' -> next_event (b)[g - 3] (b = '1'));
end behav;
