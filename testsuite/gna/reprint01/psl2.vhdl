entity psl2 is
  port (clk, a, b, c : bit);
end;

architecture behav of psl2 is
begin
  --  Explicit clock.
  a1 : assert always (a = '1' -> next b = '1') @rising_edge (clk);
  a2 : assert (always a = '1') @rising_edge (clk);
  c1 : cover {a = '1'; b = '1'} @rising_edge (clk);
end behav;

vunit v1 (psl2 (behav))
{
  signal s : bit;
  type t is (t1, t2);
  function f (x : bit) return bit is
  begin
    return not x;
  end f;

  default clock is rising_edge (clk);
  sequence s1 is {a = '1'; b = '1'};
  property p1 is always (a = '1' -> next b = '1');

  s <= f (a);
  lab1 : assert p1;
  lab2 : cover s1;
  gen : if true generate
    lab3 : assert always (s = '1' -> next c = '1');
  end generate gen;
}

vunit v2 (psl2 (behav))
{
  property p2 is always (b = '1' -> next c = '1');
}

vunit v3 (psl2 (behav))
{
  inherit v2;
}
