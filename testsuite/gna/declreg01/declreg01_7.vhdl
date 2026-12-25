--  Declaration (oper) in a declarative region (prot).
use work.declreg01_xp.all;
entity declreg01_7 is generic (g : integer := 4);
end;
architecture a of declreg01_7 is type p is protected impure function f return bit;
end protected;
  type p is protected body type t is (x0, x1);
  function "+" (l, r : t) return t is begin
  if l = r then return x0;
  else return x1;
end if;
end;
  impure function f return bit is begin
  assert x0 + x1 = x1 report "BAD" severity failure;
  return '1';
end;
end protected body;
  shared variable v : p;
  begin process begin
  assert v.f = '1';
  wait;
end process;
end;
