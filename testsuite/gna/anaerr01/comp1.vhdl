entity comp1 is end;
architecture a of comp1 is
  component c is generic (type t; function f (v : t) return t); port (i : bit); end component;
  signal s : bit;
begin
  u : c generic map (t => bit, f => s) port map (i => s);
end;
