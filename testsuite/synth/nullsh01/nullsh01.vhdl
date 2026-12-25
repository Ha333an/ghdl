library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity nullsh01_sub is
  generic (w : natural);
  port (d : std_logic_vector (w - 1 downto 0);
        n : natural range 0 to 7;
        q : out std_logic_vector (w - 1 downto 0));
end;

architecture behav of nullsh01_sub is
begin
  q <= std_logic_vector (shift_right (unsigned (d), n)
                         or shift_left (unsigned (d), n)
                         or rotate_left (unsigned (d), n));
end behav;

library ieee;
use ieee.std_logic_1164.all;

entity nullsh01 is
  port (d : std_logic_vector (3 downto 0);
        n : natural range 0 to 7;
        q : out std_logic_vector (3 downto 0));
end;

architecture behav of nullsh01 is
  signal ni, no : std_logic_vector (-1 downto 0);
begin
  --  With a null vector.
  u0 : entity work.nullsh01_sub generic map (0) port map (ni, n, no);
  u1 : entity work.nullsh01_sub generic map (4) port map (d, n, q);
end behav;
