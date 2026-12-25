library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity s9 is generic (int : integer := -5); port (a : unsigned (7 downto 0); o : out std_logic); end;
architecture rtl of s9 is
begin
  --  Out of range of natural.
  o <= a ?< int;
end;
