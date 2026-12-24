entity repro is
end repro;

architecture behav of repro is
  signal clk : bit;
begin
  --  Never stops.
  clk <= not clk after 1 ns;
end behav;
