package gnest01p is
  package g is generic (n : integer);
    function f return integer;
  end g;
  package i is new g generic map (3);
  function h return integer;
end;
package body gnest01p is
  constant c : integer := 5;
  package body g is
    constant z : integer := c + n;
    function f return integer is begin return z; end;
  end;
  function h return integer is begin return i.f; end;
end;
entity gnest01 is end;
architecture a of gnest01 is
  package j is new work.gnest01p.g generic map (4);
begin
  process begin
    assert work.gnest01p.i.f = 8 and work.gnest01p.h = 8 severity failure;
    assert j.f = 9 severity failure;
    report "ok"; wait;
  end process;
end;
