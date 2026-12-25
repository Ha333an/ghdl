package gnest03o is
  generic (m : integer);
  package g is generic (n : integer);
    function f return integer;
  end g;
  package i is new g generic map (3);
  function h return integer;
end;
package body gnest03o is
  constant c : integer := m;
  package body g is
    constant z : integer := c + n;
    function f return integer is begin return z; end;
  end;
  package k is new g generic map (10);
  function h return integer is begin return i.f + k.f; end;
end;
package gnest03i is new work.gnest03o generic map (100);
package gnest03q is
  package r is new work.gnest03i.g generic map (20);
end;
entity gnest03 is end;
architecture a of gnest03 is
  package li is new work.gnest03o generic map (200);
  package j is new work.gnest03i.g generic map (4);
  package lj is new li.g generic map (5);
begin
  process begin
    assert work.gnest03i.i.f = 103 and work.gnest03i.h = 213 severity failure;
    assert li.i.f = 203 and li.h = 413 severity failure;
    assert j.f = 104 severity failure;
    assert lj.f = 205 severity failure;
    assert work.gnest03q.r.f = 120 severity failure;
    report "ok"; wait;
  end process;
end;
