entity err2 is
end;

architecture behav of err2 is
begin
  b : block
    generic (type t; v : t);
    generic map (t => bit, v => '1');
  begin
    assert v = v;
  end block b;
end behav;
