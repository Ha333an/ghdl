library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity tb_pmux02 is end;
architecture behav of tb_pmux02 is
  signal clk : std_logic := '0'; signal s : std_logic_vector (2 downto 0) := "000";
  signal a, b, c, d, e, o, q : std_logic_vector (3 downto 0) := "0000";
begin
  dut : entity work.pmux02 port map (clk, s, a, b, c, d, e, o, q);
  process variable r, x : std_logic_vector (3 downto 0) := "0000"; begin
    for i in 0 to 255 loop
      s <= std_logic_vector (to_unsigned (i * 5 mod 8, 3));
      a <= std_logic_vector (to_unsigned (i * 3 mod 16, 4)); b <= std_logic_vector (to_unsigned (i / 16, 4));
      e <= std_logic_vector (to_unsigned (i * 7 / 4 mod 16, 4));
      wait for 1 ns;
      case s is
        when "000" => x := a;
        when "001" => x := b;
        when "010" | "011" | "100" => x := "1010";
        when "101" => x := a xor b;
        when others => x := r;
      end case;
      assert o = x and q = r severity failure;
      case s is
        when "000" => r := a;
        when "001" => r := b;
        when "010" => r := a xor b;
        when "011" => r := not r;
        when "100" => r := e;
        when others => null;
      end case;
      clk <= '1'; wait for 1 ns; clk <= '0'; wait for 1 ns;
    end loop;
    wait;
  end process;
end;
