entity e1 is end;
architecture behav of e1 is
  constant c : natural := 2;
  --  A choice is out of range.
  constant s : string (1 to 3) := (1 => 'a', 0 => 'b', 3 => 'c');
begin
  assert s (c) = 'b';
  assert s & 'f' = "abcf";
end;
