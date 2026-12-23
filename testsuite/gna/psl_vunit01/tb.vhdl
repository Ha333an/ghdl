library ieee;
use ieee.std_logic_1164.all;

entity tb is
end tb;

architecture behav of tb is
  component cnt is
    generic (max : natural := 5);
    port (clk, rst : std_logic;
          en : std_logic;
          val : out natural;
          ovf : out std_logic);
  end component;
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal en : std_logic := '0';
  signal val1, val2 : natural;
  signal ovf1, ovf2 : std_logic;
begin
  clk <= not clk after 5 ns when now < 400 ns;
  rst <= '0' after 12 ns;
  en <= not en after 33 ns when now < 400 ns;

  dut1 : cnt generic map (max => 5)
    port map (clk, rst, en, val1, ovf1);
  dut2 : entity work.cnt generic map (max => 3)
    port map (clk, rst, en, val2, ovf2);
end behav;
