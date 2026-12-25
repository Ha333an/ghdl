package gsub_pkg is
  type rec is record a, b : integer; end record;
  type arr is array (natural range <>) of integer;
  function gz generic (n : integer := 5) return integer;
  function g1 generic (n : integer) parameter (v : integer) return integer;
  function ga generic (n : integer) parameter (v : integer) return arr;
  function gr generic (n : integer) return rec;
  function gres generic (n : integer) parameter (v : arr) return integer;
  function gop generic (n : integer) parameter (l, r : rec) return rec;
  procedure gp generic (n : integer) parameter (v : inout integer);
  procedure gpz generic (n : integer);
  function fz is new gz generic map (3);
  function f1 is new g1 generic map (10);
  function fa is new ga generic map (4);
  function fr is new gr generic map (7);
  function fres is new gres generic map (0);
  function "+" is new gop generic map (0);
  procedure p is new gp generic map (2);
  procedure pz is new gpz generic map (2);
  type cp is protected procedure add (v : integer); impure function get return integer; end protected;
  shared variable cnt : cp;
end;
package body gsub_pkg is
  type cp is protected body variable c : integer := 0; procedure add (v : integer) is begin c := c + v; end; impure function get return integer is begin return c; end; end protected body;
  function gz generic (n : integer := 5) return integer is begin return n; end;
  function g1 generic (n : integer) parameter (v : integer) return integer is begin return v + n; end;
  function ga generic (n : integer) parameter (v : integer) return arr is
    variable r : arr (1 to n); begin for i in r'range loop r (i) := i * v; end loop; return r; end;
  function gr generic (n : integer) return rec is begin return (n, n + 1); end;
  function gres generic (n : integer) parameter (v : arr) return integer is
    variable r : integer := n; begin for i in v'range loop r := r + v (i); end loop; return r; end;
  function gop generic (n : integer) parameter (l, r : rec) return rec is
    begin return (l.a + r.a + n, l.b + r.b + n); end;
  procedure gp generic (n : integer) parameter (v : inout integer) is begin v := v + n; end;
  procedure gpz generic (n : integer) is begin cnt.add (n); end;
end;
