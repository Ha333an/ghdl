library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity conv1 is port (a : std_logic_vector (3 downto 0); o : out std_logic_vector (3 downto 0)); end;
architecture a of conv1 is begin
  o <= std_logic_vector (signed (to_integer (signed (a)), 4));
end;
