entity psl2 is end;
architecture a of psl2 is
  signal clk, a : bit;
  default clock is clk'event and clk = '1';
begin
  c1 : cover {a} severity error;
end;
