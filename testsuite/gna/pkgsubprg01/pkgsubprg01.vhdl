package gen_pkg is
  generic (type t;
           k : t;
           function img (x : t) return string is <>;
           procedure incr (variable x : inout t);
           function "<" (l, r : t) return boolean is <>);
  subtype st is t;
end gen_pkg;

entity pkgsubprg01 is
end;

architecture behav of pkgsubprg01 is
  function img (x : integer) return string is
  begin
    return "i" & integer'image (x);
  end img;

  procedure incr_int (variable x : inout integer) is
  begin
    x := x + 1;
  end incr_int;

  package inst is new work.gen_pkg
    generic map (t => integer, k => 5, incr => incr_int);
begin
  --  The formal generics of an instance are visible by selection.
  process
    variable v : inst.t := 3;
    variable w : inst.st := 4;
  begin
    assert inst.img (v) = "i3" severity failure;
    assert inst.img (x => w) = "i4" severity failure;
    inst.incr (v);
    assert v = 4 severity failure;
    assert inst."<" (v, inst.k) severity failure;
    assert not inst."<" (v, w) severity failure;
    report "done";
    wait;
  end process;
end behav;
