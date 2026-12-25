--  The default clock of an entity doesn't apply to another entity.
entity psl1_e is
  port (clk1, a, b : in bit);
  default clock is clk1'event and clk1 = '1';
end;
entity psl1 is
  port (a, b : in bit);
begin
  assert always a -> next b;
end;
