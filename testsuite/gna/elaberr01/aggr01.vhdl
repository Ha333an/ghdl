entity aggr01 is
  generic (w : natural := natural'high);
end;
architecture behav of aggr01 is
  constant c : bit_vector (w downto 0) := (others => '1');
begin
  assert c (0) = '1';
end;
