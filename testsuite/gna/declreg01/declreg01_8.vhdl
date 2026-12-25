--  Declaration (prot) in a declarative region (recur).
use work.declreg01_xp.all;
entity declreg01_8 is generic (g : integer := 4);
end;
architecture a of declreg01_8 is impure function p (n : integer) return integer is type pt is protected procedure inc;
  impure function get return integer;
end protected;
  type pt is protected body variable c : integer := g;
  procedure inc is begin
  c := c + 1;
end;
  impure function get return integer is begin
  return c;
end;
end protected body;
  begin assert true report "BAD" severity failure;
  if n = 0 then return 0;
end if;
  return 1 + p (n - 1);
end;
  begin process begin
  assert p (3) = 3 severity failure;
  wait;
end process;
end;
