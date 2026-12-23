library ieee;
use ieee.std_logic_1164.all;

entity err_param2 is
  port (clk, a, b, c : std_logic;
        v : std_logic_vector (4 downto 0));
end;

architecture behav of err_param2 is
begin
  default clock is rising_edge (clk);

  property p1 (const n) is always n;

  --  A number is not a property.
  a1 : assert p1 (3);
end behav;
