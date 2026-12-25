library ieee;
use ieee.std_logic_1164.all;

entity tb_slice14 is
end;

architecture behav of tb_slice14 is
  signal a : std_logic_vector (7 downto 0) := "00010100";
  signal b : std_logic_vector (0 to 7) := "00001010";
  signal n : std_logic_vector (1 downto 0) := "10";
  signal q, r : std_logic_vector (2 downto 0);
begin
  dut : entity work.slice14 port map (a, b, n, q, r);

  process
  begin
    wait for 1 ns;
    assert q = "101" severity failure;
    assert r = "101" severity failure;
    a <= "11101011";
    b <= "11110101";
    n <= "01";
    wait for 1 ns;
    assert q = "010" severity failure;
    assert r = "010" severity failure;
    wait;
  end process;
end behav;
