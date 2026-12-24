entity psl1 is
end entity;

architecture a of psl1 is
  signal clk, v : bit;
begin
  clk <= '1' after 1 ns, '0' after 2 ns, '1' after 3 ns;
  default clock is rising_edge (clk);
  assert always v = '1';
end;
