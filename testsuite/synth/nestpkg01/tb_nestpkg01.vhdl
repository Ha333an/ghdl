library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity tb_nestpkg01 is end;
architecture behav of tb_nestpkg01 is
  signal i, a, b, c, d, e : unsigned (7 downto 0);
begin
  dut : entity work.nestpkg01 port map (i, a, b, c, d, e);
  process begin
    for k in 0 to 255 loop
      i <= to_unsigned (k, 8); wait for 1 ns;
      assert a = (i xor x"55") + 3 severity failure;
      assert b = i + 4 severity failure;
      assert c = i + 26 severity failure;
      assert d = i + 8 severity failure;
      assert e = i + 7 severity failure;
    end loop;
    wait;
  end process;
end;
