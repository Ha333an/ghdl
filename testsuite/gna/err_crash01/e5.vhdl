entity e5 is port (clk, a : bit); end;
architecture behav of e5 is
begin
  default clock is clk'event and clk = '1';
  sequence s1 (sequence x x) is {x};
  sequence s2 (boolean x, , y) is {x};
end;
