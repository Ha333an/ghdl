entity tb_intexp01 is
end;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

architecture behav of tb_intexp01 is
  signal a : std_logic_vector (3 downto 0);
  signal sq, p7, sum, dif : std_logic_vector (31 downto 0);
begin
  dut : entity work.intexp01 port map (a, sq, p7, sum, dif);

  process
    variable i, x3 : integer;
  begin
    for n in 0 to 15 loop
      a <= std_logic_vector (to_unsigned (n, 4));
      wait for 1 ns;
      i := n;
      if n >= 8 then
        i := n - 16;
      end if;
      x3 := i * i * i;
      assert to_integer (signed (sq)) = i * i severity failure;
      assert to_integer (signed (p7)) = x3 * x3 * i severity failure;
      assert to_integer (signed (dif)) = x3 - 2 ** n severity failure;
      assert to_integer (signed (sum)) = 1 + i + i * i + x3 + x3 * i
        severity failure;
    end loop;
    wait;
  end process;
end behav;
