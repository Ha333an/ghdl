library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_dff_tree is
end;

architecture behav of tb_dff_tree is
  signal clk, rst, rst2, en : std_logic := '0';
  signal inp : std_logic_vector (7 downto 0) := x"00";
  signal o1, o3 : std_logic_vector (7 downto 0);
  signal o2 : std_logic_vector (3 downto 0);
  signal o4 : std_logic;
begin
  dut : entity work.dff_tree
    port map (clk => clk, rst => rst, rst2 => rst2, en => en, inp => inp,
              o1 => o1, o2 => o2, o3 => o3, o4 => o4);

  process
    procedure pulse is
    begin
      wait for 1 ns;
      clk <= '1';
      wait for 1 ns;
      clk <= '0';
      wait for 1 ns;
    end pulse;
  begin
    --  Asynchronous resets, without clock.
    rst <= '1';
    wait for 1 ns;
    assert o1 = "00100000" severity failure;
    assert o2 = x"0" severity failure;
    assert o3 = "01101011" severity failure;
    assert o4 = '0' severity failure;

    pulse;
    assert o2 = x"3" severity failure;

    rst <= '0';
    rst2 <= '1';
    wait for 1 ns;
    assert o3 = "01111010" severity failure;
    pulse;
    assert o3 = "01111010" severity failure;
    rst2 <= '0';

    en <= '1';
    inp <= b"1_001_01_10";
    pulse;
    assert o1 = "10001011" severity failure;
    assert o2 = "0110" severity failure;
    assert o3 = "10010011" severity failure;
    assert o4 = '0' severity failure;

    inp <= b"0_110_11_01";
    pulse;
    assert o1 = "01100110" severity failure;
    assert o2 = "1101" severity failure;
    assert o3 = "01111100" severity failure;
    assert o4 = '1' severity failure;

    en <= '0';
    inp <= b"1_010_00_00";
    pulse;
    assert o1 = "01100111" severity failure;
    assert o2 = "1101" severity failure;
    assert o3 = "01110101" severity failure;
    assert o4 = '1' severity failure;

    inp <= b"0_010_00_10";
    pulse;
    assert o4 = '0' severity failure;

    --  Partial reset, other elements keep their value.
    rst <= '1';
    wait for 1 ns;
    assert o1 = "01100110" severity failure;
    wait;
  end process;
end;
