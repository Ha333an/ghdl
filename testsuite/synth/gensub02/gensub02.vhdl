use work.gensub02_pkg.all;
entity gensub02_c is
  generic (type t; function "+" (l, r : t) return t; function "=" (l, r : t) return boolean;
           function f (v : integer) return integer; function "-" (v : integer) return integer;
           procedure p (signal o : out t; i : t));
  port (i, j : t; k : integer range 0 to 255; o, q : out t; e, ne : out boolean; n, m : out integer range 0 to 255);
end;
architecture a of gensub02_c is
begin
  o <= i + j;
  e <= i = j;
  ne <= "=" (r => i, l => j) and i /= j;
  n <= f (v => k);
  m <= -k;
  process (i) begin p (q, i); end process;
end;
use work.gensub02_pkg.all;
entity gensub02 is
  port (i, j : rec; k : integer range 0 to 255; o, q, o2, q2 : out rec; e, ne, e2, ne2 : out boolean; n, m, n2, m2 : out integer range 0 to 255);
end;
architecture a of gensub02 is
  component gensub02_c is
  generic (type t; function "+" (l, r : t) return t; function "=" (l, r : t) return boolean;
           function f (v : integer) return integer; function "-" (v : integer) return integer;
           procedure p (signal o : out t; i : t));
  port (i, j : t; k : integer range 0 to 255; o, q : out t; e, ne : out boolean; n, m : out integer range 0 to 255);
  end component;
begin
  c1 : entity work.gensub02_c generic map (rec, plus, eq, two, two, dbl) port map (i, j, k, o, q, e, ne, n, m);
  c2 : gensub02_c generic map (rec, plus, "=", two, two, dbl) port map (i, j, k, o2, q2, e2, ne2, n2, m2);
end;
