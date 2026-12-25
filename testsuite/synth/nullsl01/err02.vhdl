library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity err02 is port (k : natural range 0 to 3; d : std_logic_vector (7 downto 0); o : out std_logic_vector (7 downto 0)); end;
architecture a of err02 is
  procedure inv (v : inout std_logic_vector) is begin v := not v; end;
begin
  process (all) variable x : std_logic_vector (7 downto 0); begin x := d; inv (x (2 downto k)); o <= x; end process;
end;
