--  Default subprogram which is the operator of a generic type.
package gendep01_2_pkg is
  generic (type t; k : t;
           function eq (l, r : t) return boolean is "=";
           function ne (l, r : t) return boolean is "/=");
  function same (x : t) return boolean;
  function diff (x : t) return boolean;
end;

package body gendep01_2_pkg is
  function same (x : t) return boolean is
  begin
    return eq (x, k);
  end same;
  function diff (x : t) return boolean is
  begin
    return ne (x, k);
  end diff;
end;

entity gendep01_2 is
end;

architecture behav of gendep01_2 is
  package pi is new work.gendep01_2_pkg
    generic map (t => integer, k => 3);
  package pv is new work.gendep01_2_pkg
    generic map (t => bit_vector, k => "01");
begin
  process
  begin
    assert pi.same (3) and pi.diff (4) and not pi.same (4) severity failure;
    assert pv.same ("01") and pv.diff ("011") severity failure;
    report "done";
    wait;
  end process;
end behav;
