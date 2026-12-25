library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity aggr1 is end;
architecture a of aggr1 is
  type t is array (rising_edge range <>) of std_logic_vector;
  signal s : t (0 to 1)(3 downto 0);
begin s <= (others => (others => '0')); end;
