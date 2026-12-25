package gnest04o is
  generic (m : integer);
  package g is generic (type t; n : integer);
    function f return integer;
  end g;
  package i is new g generic map (bit, 3);
  function h return integer;
end;
package body gnest04o is
  constant c : integer := m;
  package body g is
    constant z : integer := c + n;
    function f return integer is begin return z; end;
  end;
  package k is new g generic map (bit, 10);
  function h return integer is begin return i.f + k.f; end;
end;
package gnest04i is new work.gnest04o generic map (100);
package gnest04q is
  package r is new work.gnest04i.g generic map (bit, 20);
end;
entity gnest04 is end;
architecture a of gnest04 is
  package li is new work.gnest04o generic map (200);
  package j is new work.gnest04i.g generic map (bit, 4);
  package lj is new li.g generic map (bit, 5);
begin
  process begin
    assert work.gnest04i.i.f = 103 and work.gnest04i.h = 213 severity failure;
    assert li.i.f = 203 and li.h = 413 severity failure;
    assert j.f = 104 severity failure;
    assert lj.f = 205 severity failure;
    assert work.gnest04q.r.f = 120 severity failure;
    report "ok"; wait;
  end process;
end;
