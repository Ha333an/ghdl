package gengen01_gs4_p is
  generic (type t; function op (l, r : t) return t);
  type vec is array (natural range <>) of t;
  function f (v : t) return t;
end;
package body gengen01_gs4_p is function f (v : t) return t is begin return op (v, v); end; end;
entity gengen01_gs4_e is generic (type t; function op (l, r : t) return t); port (i, j : t; o : out t); end;
architecture a of gengen01_gs4_e is
  function g generic (type u) parameter (x : u) return u is begin return x; end;
  function g1 is new g generic map (t);
begin
  o <= g1 (op (i, j));
end;
entity gengen01_gs4 is end;
architecture a of gengen01_gs4 is
  subtype bv8 is bit_vector (1 to 8);
  function op1 (l, r : bv8) return bv8 is begin return not l; end;
  component gengen01_gs4_e is generic (type t; function op (l, r : t) return t); port (i, j : t; o : out t); end component;
  signal i, o : bit_vector (1 to 8) := x"03"; 
begin
  u0 : gengen01_gs4_e generic map (bit_vector (1 to 8), op1) port map (i, i, o);
  process begin wait for 1 ns; assert o = x"FC" severity failure; report "ok"; wait; end process;
end;
