library ieee;
use ieee.std_logic_1164.all;

entity tb_psl_defclk02 is
end tb_psl_defclk02;

architecture behav of tb_psl_defclk02 is
  signal clk, clk2, a, b : std_logic := '0';
begin
  dut : entity work.psl_defclk02 port map (clk, clk2, a, b);

  process
  begin
    a <= '1';
    wait for 1 ns;
    clk <= '1';
    wait for 1 ns;
    clk <= '0';
    a <= '0';
    wait for 1 ns;
    clk <= '1';
    wait for 1 ns;
    clk <= '0';
    a <= '1';
    clk2 <= '1';
    wait for 1 ns;
    clk2 <= '0';
    wait for 1 ns;
    a <= '0';
    clk2 <= '1';
    wait for 1 ns;
    clk2 <= '0';
    wait for 1 ns;
    wait;
  end process;
end behav;
