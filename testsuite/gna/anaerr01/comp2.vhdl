library ieee;
entity comp2 is end;
architecture a of comp2 is
  component c is generic (type t); port (i : t); end component;
  signal s : bit_vector (0 to 3);
begin
  u : c generic map (t => bit_vector (0 to 3)) port map (ieee (2) => s (0));
end;
