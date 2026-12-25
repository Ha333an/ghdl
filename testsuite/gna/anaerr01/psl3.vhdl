entity psl3 is end;
architecture a of psl3 is
  signal clk, a : bit;
  signal v : bit_vector (0 to 1);
  default clock is clk'event and clk = '1';
begin
  a1 : assert forall v in {0 to 1}: always (v (1) = '1' -> next a);
end;
