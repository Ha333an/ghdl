--  Declaration (ipkg) in a declarative region (gpkg).
use work.declreg01_xp.all;
package declreg01_5_gp is generic (g : integer);
package gi is new work.declreg01_xg generic map (g, bit);
end;
entity declreg01_5 is end;
architecture a of declreg01_5 is package ip is new work.declreg01_5_gp generic map (4);
use ip.all;
  begin process begin
  assert gi.f ('1') = g + 3 report "BAD" severity failure;
  wait;
end process;
end;
