entity e4 is port (clk, a : bit); end;
architecture behav of e4 is
  default clock is clk'event and clk = '1';
  --  Errors in the parameters.
  property p1 (x; const n) is always a;
  property p2 (const n; ) is always a;
begin
end;
