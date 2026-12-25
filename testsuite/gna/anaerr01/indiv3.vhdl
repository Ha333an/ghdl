entity indiv3_sub is
  port (i : bit; o : out bit_vector (1 downto 0));
end;

entity indiv3 is
end;

architecture behav of indiv3 is
  component indiv3_sub is
    port (i : bit; o : out bit_vector (1 downto 0));
  end component;
  signal s : bit;
begin
  c1 : indiv3_sub port map (i => s, o (0) => open, o (1) => s, o (1) => open);
  c2 : indiv3_sub port map (i => s, o (1) => open, o (1) => s, o (0) => s);
end;
