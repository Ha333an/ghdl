--  Declaration (cond) in a declarative region (arch).
use work.declreg01_xp.all;
entity declreg01_1 is generic (g : integer := 4);
end;
architecture a of declreg01_1 is type arr is array (1 to g) of bit_vector (g downto 1);
  constant z : arr := (others => (others => '1'));
  begin process begin
  assert z (1) = z (g) and z'element'length = g report "BAD" severity failure;
  wait;
end process;
end;
