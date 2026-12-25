package gengen01_gp1_p is
  generic (type t);
  type wr is record x, y : t; end record;
  type vec is array (natural range <>) of t;
end;
entity gengen01_gp1_e is generic (package gpi is new work.gengen01_gp1_p generic map (<>)); port (i, j : gpi.t; o : out gpi.t); end;
architecture a of gengen01_gp1_e is
  signal w : gpi.wr;
  signal v : gpi.vec (0 to 1);
begin
  w <= (i, j); v <= (w.y, w.x); o <= v (0);
end;
entity gengen01_gp1 is end;
architecture a of gengen01_gp1 is
  type rc is record a : integer; b : bit_vector (1 to 3); end record;
  package pi is new work.gengen01_gp1_p generic map (rc);
  package pj is new work.gengen01_gp1_p generic map (integer);
  signal i, j, o : rc; signal ii, ij, io : integer;
begin
  u0 : entity work.gengen01_gp1_e generic map (pi) port map (i, j, o);
  u1 : entity work.gengen01_gp1_e generic map (pj) port map (ii, ij, io);
  process begin j <= (5, "101"); ij <= 7; wait for 1 ns; assert o = (5, "101") and io = 7 severity failure; report "ok"; wait; end process;
end;
