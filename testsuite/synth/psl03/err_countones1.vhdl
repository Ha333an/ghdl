library ieee;
use ieee.std_logic_1164.all;

entity err_countones1 is
  port (clk, a, b, c : std_logic;
        v : std_logic_vector (4 downto 0));
end;

architecture behav of err_countones1 is
begin
  default clock is rising_edge (clk);

  --  Not a vector.
  a1 : assert always countones (a) = 1;
end behav;
