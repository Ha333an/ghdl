entity err01 is end;
architecture a of err01 is
  signal s : integer := 7;
  impure function gi generic (n : integer) parameter (v : integer)
    return integer is
  begin
    return v + n + s;
  end;
  function f2 is new gi generic map (2);
  --  Error: a pure function cannot call an impure function.
  function calls (v : integer) return integer is
  begin
    return f2 (v);
  end;
begin
  assert calls (1) = 10;
end;
