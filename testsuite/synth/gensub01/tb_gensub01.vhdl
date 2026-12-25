library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_gensub01 is end;

architecture behav of tb_gensub01 is
  signal clk : std_logic := '0';
  signal a, b, x, y, z, w : unsigned (7 downto 0) := x"00";
begin
  dut : entity work.gensub01 port map (clk, a, b, x, y, z, w);
  process
    variable e : natural := 0;
  begin
    for i in 0 to 20 loop
      a <= to_unsigned ((i * 37) mod 256, 8);
      b <= to_unsigned ((i * 91 + 5) mod 256, 8);
      wait for 1 ns;
      assert x = not (a + 3) severity failure;
      assert y = b + 5 severity failure;
      assert z = b + 7 severity failure;
      clk <= '1';
      wait for 1 ns;
      e := (e + to_integer (a) + 2) mod 256;
      assert w = e severity failure;
      clk <= '0';
      wait for 1 ns;
    end loop;
    wait;
  end process;
end;
