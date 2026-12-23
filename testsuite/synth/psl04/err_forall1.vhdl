library ieee;
use ieee.std_logic_1164.all;

entity err_forall1 is
  port (clk, rst, a, b : std_logic;
        v, w : std_logic_vector (4 downto 0));
end;

architecture behav of err_forall1 is
begin
  default clock is rising_edge (clk);

  a1 : assert forall i in {3 to 0}: always (v (i) = '1' -> next (a = '1'));
end behav;
