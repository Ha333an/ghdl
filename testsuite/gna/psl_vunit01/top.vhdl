entity top is end;
architecture behav of top is
  signal clk, q1, q2 : bit;
begin
  clk <= not clk after 5 ns when now < 60 ns;
  u1 : entity work.sub (a1) port map (clk, q1);
  g : for i in 1 to 2 generate
    signal q : bit;
  begin
    u2 : entity work.sub (a2) port map (clk, q);
  end generate;
end behav;
