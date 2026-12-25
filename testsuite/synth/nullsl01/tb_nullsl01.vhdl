library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity tb_nullsl01 is end;
architecture a of tb_nullsl01 is
  signal clk : std_logic := '0'; signal k : unsigned (1 downto 0); signal d, q, r, s, t, v, x : std_logic_vector (7 downto 0) := x"00";
begin
  u : entity work.nullsl01 port map (clk, k, d, q, r, s, t, v);
  process begin
    for i in 0 to 15 loop
      k <= to_unsigned (i, 2); d <= std_logic_vector (to_unsigned (i * 37 + 5, 8)); wait for 1 ns; clk <= '1'; wait for 1 ns; clk <= '0'; x <= x xor d; wait for 1 ns;
      assert q = d and r = x and s = d and t = "0000000" & d (0) and v = d severity failure;
    end loop;
    report "ok"; wait;
  end process;
end;
