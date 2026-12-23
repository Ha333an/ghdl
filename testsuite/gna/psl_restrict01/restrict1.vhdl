library ieee;
use ieee.std_logic_1164.all;

entity restrict1 is
end restrict1;

architecture behav of restrict1 is
  signal clk : std_logic := '0';
begin
  clk <= not clk after 5 ns when now < 100 ns;

  default clock is rising_edge (clk);

  --  Ignored by simulation.
  restrict {(clk = '1')[*]};
end behav;
