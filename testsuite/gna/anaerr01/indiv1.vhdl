entity indiv1 is end;
architecture a of indiv1 is
  component c is port (i : bit_vector (0 to 1)); end component;
  signal s : bit;
begin
  u : c port map (i (0) => s, i ("01") => s);
end;
