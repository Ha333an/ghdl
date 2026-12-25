entity err3 is
end;

architecture behav of err3 is
  function inc (x : integer) return integer is
  begin
    return x + 1;
  end inc;
begin
  b : block
    generic (function f (x : integer) return integer);
    generic map (f => inc);
  begin
    assert f (1) = 2;
  end block b;
end behav;
