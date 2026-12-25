package gengen01_gs5_p is
  generic (type t; function op (l, r : t) return t);
  type vec is array (natural range <>) of t;
  function f (v : t) return t;
end;
package body gengen01_gs5_p is function f (v : t) return t is begin return op (v, v); end; end;
entity gengen01_gs5_e is generic (type t; function op (l, r : t) return t); port (i, j : t; o : out t); end;
architecture a of gengen01_gs5_e is
  package lp is new work.gengen01_gs5_p generic map (t => t, op => op);
  signal s : lp.vec (0 to 1);
begin
  s <= (i, lp.f (j)); o <= s (1);
end;
-- nested use of the type
entity gengen01_gs5_n is generic (type t; function op (l, r : t) return t); port (i, j : t; o, q : out t); end;
architecture a of gengen01_gs5_n is
  component gengen01_gs5_e is generic (type t; function op (l, r : t) return t); port (i, j : t; o : out t); end component;
begin
  u0 : gengen01_gs5_e generic map (t, op) port map (i, j, o);
  u1 : entity work.gengen01_gs5_e generic map (t, op) port map (i, j, q);
end;
entity gengen01_gs5_m is generic (w : natural); port (i : bit_vector (1 to w); o, q, r, s : out bit_vector (1 to w)); end;
architecture a of gengen01_gs5_m is
  subtype bv8 is bit_vector (1 to w);
  function op1 (l, r : bv8) return bv8 is begin return not l; end;
  component gengen01_gs5_e is generic (type t; function op (l, r : t) return t); port (i, j : t; o : out t); end component;
begin
  u0 : gengen01_gs5_e generic map (bit_vector (1 to w), op1) port map (i, i, o);
  u1 : entity work.gengen01_gs5_e generic map (bit_vector (1 to w), op1) port map (i, i, q);
  u2 : entity work.gengen01_gs5_n generic map (bit_vector (1 to w), op1) port map (i, i, r, s);
end;
entity gengen01_gs5 is end;
architecture a of gengen01_gs5 is
  signal i, o, q, r, s : bit_vector (1 to 8) := x"03"; 
  signal i2, o2, q2, r2, s2 : bit_vector (1 to 12) := x"003"; 
begin
  u0 : entity work.gengen01_gs5_m generic map (8) port map (i, o, q, r, s);
  u1 : entity work.gengen01_gs5_m generic map (12) port map (i2, o2, q2, r2, s2);
  process begin wait for 1 ns; assert o & q & r & s = x"FCFCFCFC" severity failure; assert o2 & q2 & r2 & s2 = x"FFCFFCFFCFFC" severity failure; report "ok"; wait; end process;
end;
