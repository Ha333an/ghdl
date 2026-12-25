--  Declaration (gfunc) in a declarative region (ent).
entity declreg01_3 is generic (g : integer := 4);
  function gf generic (type t;
  k : integer) parameter (x : t) return integer is begin
  return k;
end;
  function gi is new gf generic map (bit, g);
end;
architecture a of declreg01_3 is begin
  process begin
  assert gi ('0') = g report "BAD" severity failure;
  wait;
end process;
end;
