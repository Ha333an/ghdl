entity tb_urot02 is
end tb_urot02;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

architecture behav of tb_urot02 is
  signal v    : unsigned(2 downto 0);
  signal q    : unsigned(7 downto 0);
  signal lo   : unsigned(2 downto 0);
begin
  dut: entity work.urot02
    port map (v, q, lo);

  process
  begin
    for i in 0 to 7 loop
      for j in 0 to 255 loop
        v <= to_unsigned (i, 3);
        q <= to_unsigned (j, 8);
        wait for 1 ns;
        assert lo = rotate_left (v, j) severity failure;
      end loop;
    end loop;
    wait;
  end process;
end behav;
