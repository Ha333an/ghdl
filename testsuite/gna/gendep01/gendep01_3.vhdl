--  Pure generic functions through an interface package, and default binding.
package gendep01_3_pkg is
  generic (type t; k : t; function f (x : t) return t);
  constant c : t := f (k);
  function get (x : t) return t;
end;

package body gendep01_3_pkg is
  function get (x : t) return t is
  begin
    return f (f (x));
  end get;
end;

package gendep01_3_fn is
  function inc (x : integer) return integer;
end;

package body gendep01_3_fn is
  function inc (x : integer) return integer is
  begin
    return x + 1;
  end inc;
end;

package gendep01_3_inst is new work.gendep01_3_pkg
  generic map (t => integer, k => 5, f => work.gendep01_3_fn.inc);

entity gendep01_3_sub is
  generic (package q is new work.gendep01_3_pkg generic map (<>));
end;

architecture behav of gendep01_3_sub is
  pure function chk return boolean is
  begin
    return q."=" (q.get (q.k), q.f (q.c));
  end chk;
begin
  assert chk severity failure;
end behav;

entity gendep01_3 is
end;

architecture behav of gendep01_3 is
  component gendep01_3_sub is
    generic (package q is new work.gendep01_3_pkg generic map (<>));
  end component;
begin
  u1 : gendep01_3_sub generic map (work.gendep01_3_inst);
  u2 : entity work.gendep01_3_sub generic map (work.gendep01_3_inst);
end behav;
