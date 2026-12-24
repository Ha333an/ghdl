library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

entity ws is
end ws;

architecture sim of ws is
  signal clk : std_logic := '0';
  signal cnt : unsigned (7 downto 0) := (others => '0');
  signal num : integer := 7;
begin
  clk <= not clk after 5 ns;
  cnt <= cnt + 1 when rising_edge (clk);
  process
  begin
    num <= 9 after 12 ns;
    wait for 47 ns;
    num <= 13;
    wait for 0 ns;
    finish;
  end process;
end architecture;
