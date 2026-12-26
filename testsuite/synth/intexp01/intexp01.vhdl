library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--  Integer exponentiation with a constant exponent.
entity intexp01 is
  port (a : std_logic_vector (3 downto 0);
        sq, p7, sum, dif : out std_logic_vector (31 downto 0));
end;

architecture behav of intexp01 is
  signal i : integer range -8 to 7;
  signal n : natural range 0 to 15;
begin
  i <= to_integer (signed (a));
  n <= to_integer (unsigned (a));
  sq <= std_logic_vector (to_signed (i ** 2, 32));
  p7 <= std_logic_vector (to_signed (i ** 7, 32));
  dif <= std_logic_vector (to_signed (i ** 3 - 2 ** n, 32));

  process (all)
    variable x : integer;
  begin
    x := 0;
    for k in 0 to 4 loop
      x := x + i ** k;
    end loop;
    sum <= std_logic_vector (to_signed (x, 32));
  end process;
end behav;
