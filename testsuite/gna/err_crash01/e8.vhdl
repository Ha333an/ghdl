entity e8_mid is
  generic (type t; function f (a, b : t) return t);
end;
architecture behav of e8_mid is begin end;
entity e8 is end;
architecture behav of e8 is
  function addn (a, b : integer) return integer is begin return a + b; end;
begin
  --  The type is not associated.
  u : entity work.e8_mid generic map (f => addn);
end;
