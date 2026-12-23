entity repro is
end repro;

architecture behav of repro is
  signal clk : bit;
  signal v : natural;
begin
  clk <= not clk after 5 ns when now < 60 ns;
  v <= v + 1 when rising_edge (clk);

  default clock is rising_edge (clk);

  --  Fails at 25 ns and 45 ns.
  odd : assert always (v /= 2 and v /= 4);

  b : block
  begin
    --  At 35 ns.
    three : cover {v = 3};
  end block;
end behav;
