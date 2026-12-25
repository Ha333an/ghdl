package gengen01_gr1_p is
  generic (type t);
  type wr is record x, y : t; end record;
  type vec is array (natural range <>) of t;
  function f (v : t; w : wr) return t;
  procedure p (i : t; o : out t);
  function fold (v : vec) return t;
end;
package body gengen01_gr1_p is function f (v : t; w : wr) return t is begin return w.y; end;
  procedure p (i : t; o : out t) is variable w : wr := (i, i); begin o := w.x; end;
  function fold (v : vec) return t is variable r : t := v (v'left); begin return r; end;
end;
entity gengen01_gr1_e is generic (package gpi is new work.gengen01_gr1_p generic map (<>)); port (i, j : gpi.t; o, q : out gpi.t); end;
architecture a of gengen01_gr1_e is
  signal w : gpi.wr;
begin
  o <= gpi.f (i, w);
  process (all) variable v : gpi.t; begin gpi.p (i, v); w <= (v, j); q <= gpi.fold ((w.x, w.y, gpi.fold ((i, j)))); end process;
end;
entity gengen01_gr1 is end;
architecture a of gengen01_gr1 is
  type rc is record a : integer; b : bit_vector (1 to 3); end record;
  package pi is new work.gengen01_gr1_p generic map (rc);
  signal i, j, o, q : rc;
begin
  u0 : entity work.gengen01_gr1_e generic map (pi) port map (i, j, o, q);
  process begin i <= (5, "101"); j <= (6, "111"); wait for 1 ns; assert o = (6, "111") and q = (5, "101") severity failure; report "ok"; wait; end process;
end;
