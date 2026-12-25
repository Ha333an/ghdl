--  Declaration (gfunc) in a declarative region (prot).
use work.declreg01_xp.all;
entity declreg01_4 is generic (g : integer := 4);
end;
architecture a of declreg01_4 is type p is protected impure function f return bit;
end protected;
  type p is protected body function gf generic (type t;
  k : integer) parameter (x : t) return integer is begin
  return k;
end;
  function gi is new gf generic map (bit, g);
  impure function f return bit is begin
  assert gi ('0') = g report "BAD" severity failure;
  return '1';
end;
end protected body;
  shared variable v : p;
  begin process begin
  assert v.f = '1';
  wait;
end process;
end;
