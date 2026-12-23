library ieee;
use ieee.std_logic_1164.all;

entity func1 is
  port (clk : std_logic;
        v : std_logic_vector(4 downto 0);
        b : bit_vector(1 downto 0));
end func1;

architecture behav of func1 is
  constant c : std_logic_vector(3 downto 0) := "01X1";
begin
  default clock is rising_edge (clk);

  assert always (onehot (v) -> countones (v) = 1);
  assert always countones (b) <= 2;
  assert always countones (c) = 2;
  assert always isunknown (c);
  assert always not isunknown (v);
end behav;
