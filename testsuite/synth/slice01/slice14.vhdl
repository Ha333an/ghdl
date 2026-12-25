library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--  The offset of the slice is constant although it is computed from a signal.
entity slice14 is
  port (a : in std_logic_vector (7 downto 0);
        b : in std_logic_vector (0 to 7);
        n : in std_logic_vector (1 downto 0);
        q, r : out std_logic_vector (2 downto 0));
end;

architecture behav of slice14 is
begin
  process (a, b, n)
    variable j : integer range 0 to 3;
  begin
    j := to_integer (unsigned (n));
    q <= a (j * 0 + 4 downto j * 0 + 2);
    r <= b (j * 0 + 4 to j * 0 + 6);
  end process;
end behav;
