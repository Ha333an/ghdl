library ieee;
use ieee.std_logic_1164.all;

entity countones1 is
  port (clk, a, b, c : std_logic;
        v : std_logic_vector (4 downto 0));
end;

architecture behav of countones1 is
begin
  default clock is rising_edge (clk);

  property p1 (boolean x) is always (x -> next (onehot (v)));

  a1 : assert always countones (v) <= 2;
  a2 : assert p1 (countones (v) = 3);
end behav;
