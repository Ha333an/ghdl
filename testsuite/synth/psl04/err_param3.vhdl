library ieee;
use ieee.std_logic_1164.all;

entity err_param3 is
  port (clk, rst, a, b : std_logic;
        v, w : std_logic_vector (4 downto 0));
end;

architecture behav of err_param3 is
begin
  default clock is rising_edge (clk);

  property p1 (const n) is always (a = '1' -> next[n - 3] (b = '1'));
  a1 : assert p1 (1);
end behav;
