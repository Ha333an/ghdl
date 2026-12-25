--  Declaration (pkgb) in a declarative region (arch).
use work.declreg01_xp.all;
entity declreg01_6 is generic (g : integer := 4);
end;
architecture a of declreg01_6 is package pk is constant z : integer;
  function f return integer;
end;
package body pk is constant z : integer := g;
  function f return integer is begin
  return z + 1;
end;
end;
  begin process begin
  assert pk.f = g + 1 report "BAD" severity failure;
  wait;
end process;
end;
