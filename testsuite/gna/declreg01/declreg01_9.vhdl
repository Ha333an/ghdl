--  Declaration (urec) in a declarative region (gpkg).
use work.declreg01_xp.all;
package declreg01_9_gp is generic (g : integer);
  type r is record a : integer;
  b : bit_vector;
end record;
  constant kr : r := (g, "101");
  subtype sr is r (b (g downto 0));
end;
entity declreg01_9 is end;
architecture a of declreg01_9 is package ip is new work.declreg01_9_gp generic map (4);
use ip.all;
  begin process begin
  assert kr.b'length = 3 and sr'(1, (g downto 0 => '0')) /= kr report "BAD" severity failure;
  wait;
end process;
end;
