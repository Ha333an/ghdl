package const1 is
  constant c : integer 3;
  function f (a : integer := c) return integer;
  function f (a : integer := c) return integer is begin return a; end;
end;
