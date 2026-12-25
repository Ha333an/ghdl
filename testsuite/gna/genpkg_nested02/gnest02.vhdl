entity gnest02 is end;
architecture a of gnest02 is
  package g is generic (type t; n : integer);
    function f return integer;
  end g;
  package i is new g generic map (bit, 3);
  package body g is
    function f return integer is begin return n; end;
  end;
begin
  assert i.f = 3 severity failure;
  assert false report "ok" severity note;
end;
