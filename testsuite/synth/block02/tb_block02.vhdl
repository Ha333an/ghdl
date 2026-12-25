library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_block02 is
end tb_block02;

architecture behav of tb_block02 is
  signal clk : std_logic := '0';
  signal i, o, p, q, r : std_logic_vector (3 downto 0);
begin
  dut: entity work.block02
    port map (clk, i, o, p, q, r);

  process
  begin
    for k in 0 to 15 loop
      i <= std_logic_vector (to_unsigned (k, 4));
      wait for 1 ns;
      --  6 + 5 + 3 = 14
      assert o = (not i xor x"e") severity failure;
      --  y = i(1) & '1' & i (3 downto 2)
      assert p = i (2) & i (1) & '1' & i (3) severity failure;
      assert to_integer (unsigned (q)) = (3 * k) mod 16 severity failure;
      assert r = (i xor (i (2 downto 0) & '1')) severity failure;
      clk <= '1';
      wait for 1 ns;
      clk <= '0';
    end loop;
    wait;
  end process;
end behav;
