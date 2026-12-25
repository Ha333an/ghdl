entity npkg03 is end;
architecture a of npkg03 is
  package gpk is generic (type t; n : integer; function img (v : t) return string);
    constant k : integer := n;
    type arr is array (natural range <>) of t;
    type rec is record a : t; b : arr (0 to 1); end record;
    function nf (v : integer; w : integer := 2) return integer;
    function mk (v : t) return arr;
    procedure pr (v : arr; r : out integer; signal s : inout integer);
    function eq (a, b : rec) return boolean;
    procedure wt (tm : time);
    type prot is protected
      procedure add (x : integer);
      impure function get return integer;
    end protected;
  end;
  package body gpk is
    function len (s : string) return integer is begin return s'length; end;
    function nf (v : integer; w : integer := 2) return integer is begin return v + k + w; end;
    function mk (v : t) return arr is variable r : arr (1 to n); begin
      r := (others => v); return r; end;
    procedure pr (v : arr; r : out integer; signal s : inout integer) is begin
      r := v'length; s <= s + len (img (v (v'left))); end;
    function eq (a, b : rec) return boolean is begin return a = b; end;
    procedure wt (tm : time) is begin wait for tm * n; end;
    type prot is protected body
      variable c : integer := n;
      procedure add (x : integer) is begin c := c + x; end;
      impure function get return integer is begin return c; end;
    end protected body;
  end;
  package i1 is new gpk generic map (t => bit, n => 1, img => to_string);
  package i3 is new gpk generic map (t => integer, n => 3, img => to_string);
  signal s : integer := 0;
begin
  process
    package i5 is new gpk generic map (t => boolean, n => 5, img => to_string);
    variable r : integer;
    variable p : i5.prot;
    procedure sub (v : integer) is
      package i7 is new gpk generic map (t => integer, n => v, img => to_string);
      use i7.all;
    begin
      assert i7.nf (1) = 3 + v and i7.mk (9) = i7.arr'(1 to v => 9) severity failure;
      i7.wt (1 ns);
    end;
    use i5.all;
  begin
    assert i1.nf (3) = 6 and i3.nf (3, 1) = 7 and i5.nf (3) = 10 severity failure;
    i1.pr (i1.mk ('1'), r, s); assert r = 1 severity failure; wait for 0 ns; assert s = 1 severity failure;
    i3.pr (i3.mk (1234), r, s); assert r = 3 severity failure; wait for 0 ns; assert s = 5 severity failure;
    i5.pr (mk (true), r, s); assert r = 5 severity failure; wait for 0 ns; assert s = 9 severity failure;
    assert i3.eq ((1, (2, 3)), (1, (2, 3))) and not i3.eq ((1, (2, 3)), (1, (2, 4))) severity failure;
    i3.wt (2 ns); assert now = 6 ns severity failure;
    p.add (2); assert p.get = 7 severity failure;
    sub (2); sub (4);
    assert now = 12 ns severity failure;
    report "ok"; wait;
  end process;
end;
