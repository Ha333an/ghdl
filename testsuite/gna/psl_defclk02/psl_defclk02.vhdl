library ieee;
use ieee.std_logic_1164.all;

entity psl_defclk02 is
  port (clk, clk2, a, b : in std_logic);
end psl_defclk02;

architecture rtl of psl_defclk02 is
  signal c : std_logic;
begin
  default clock is rising_edge (clk);
  c <= a;
  a0 : assert always a -> next b;
end rtl;
