library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity err01 is port (k : natural range 0 to 3; d : std_logic_vector (7 downto 0); o : out std_logic_vector (31 downto 31)); end;
architecture a of err01 is begin
  process (all) begin o ((k + 1) * 8 - 1 downto k * 8) <= d; end process;
end;
