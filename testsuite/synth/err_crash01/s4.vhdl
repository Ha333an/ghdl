library ieee; use ieee.std_logic_1164.all;
entity s4 is port (b : out std_logic_vector (7 downto 0)); end;
architecture rtl of s4 is
begin
  b <= (7 downto 2 => "01", others => '1');
end;
