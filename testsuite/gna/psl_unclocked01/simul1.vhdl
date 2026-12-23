entity simul1 is
end simul1;

architecture behav of simul1 is
  signal clk : bit;
  signal b, c : boolean := true;
begin
  clk <= not clk after 5 ns when now < 50 ns;
  b <= false after 42 ns;

  default clock is clk'event and clk = '1';

  assert always (clk -> c);
  assume always b;
end behav;
