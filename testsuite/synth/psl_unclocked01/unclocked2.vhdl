library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity unclocked2 is
  port (lhs, rhs : unsigned(7 downto 0);
        a, b : std_logic);
end entity;

architecture behav of unclocked2 is
begin
  assume rhs < lhs;
  assert lhs > rhs;
  assert always (a -> b);
  assert never (a and b);
  assume always (a or b);
  restrict {a = '1'};
  cover {a and b};
end architecture;
