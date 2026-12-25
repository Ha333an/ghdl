package gensub02_pkg is
  type rec is record a, b : integer range 0 to 255; end record;
  function plus (l, r : rec) return rec;
  function eq (l, r : rec) return boolean;
  function two (v : integer) return integer;
  procedure dbl (signal o : out rec; i : rec);
end;
package body gensub02_pkg is
  function plus (l, r : rec) return rec is begin return ((l.a + r.a) mod 256, (l.b + r.b) mod 256); end;
  function eq (l, r : rec) return boolean is begin return l.a = r.a; end;
  function two (v : integer) return integer is begin return (v * 2) mod 256; end;
  procedure dbl (signal o : out rec; i : rec) is begin o <= plus (i, i); end;
end;
