entity target2 is
end;

architecture behav of target2 is
  type t1 is range 0 to 7;
  type t2 is range 0 to 7;
  function "-" (l, r : bit) return t1 is
  begin
    return 0;
  end;
  function "-" (l, r : bit) return t2 is
  begin
    return 0;
  end;
  signal a, b : bit;
  signal s : bit_vector (0 to 1);
begin
  a - b <=
  s <= "00";
end;
