library ieee;
use ieee.std_logic_1164.all;

entity vunit1 is
  generic (g : natural := 3);
  port (clk, a, b : std_logic);
end;

architecture behav of vunit1 is
begin
end behav;

vunit vunit1_check (vunit1 (behav))
{
  default clock is rising_edge (clk);
  a1 : assert always (a = '1' -> next[g + 1] (b = '1'));
}
