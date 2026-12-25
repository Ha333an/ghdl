library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity tb_conv_out01 is end;
architecture a of tb_conv_out01 is
  signal i, a, g, h, l : std_logic_vector (3 downto 0) := "0000"; signal b : std_logic; signal c, k : integer;
  signal d : integer; signal e : std_logic; signal f : std_logic_vector (7 downto 0);
begin
  dut : entity work.conv_out01 port map (i, a, b, c, d, e, f, g, h, k, l);
  process variable x : unsigned (3 downto 0); begin
    for n in 0 to 15 loop
      x := to_unsigned (n, 4); i <= std_logic_vector (x); wait for 1 ns;
      assert a = not i report "a" severity failure;
      assert (b = '1') = (n > 5) report "b" severity failure;
      assert c = n + 1 report "c" severity failure;
      assert d = (n + 1) mod 16 report "d" severity failure;
      assert e = i (0) report "e" severity failure;
      assert f = i & not i report "f" severity failure;
      assert g = i report "g" severity failure;
      assert k = to_integer (x xor "0011") + 1 report "k" severity failure;
      assert l = (i xor "0011") report "l" severity failure;
    end loop;
    report "ok"; wait;
  end process;
end;
