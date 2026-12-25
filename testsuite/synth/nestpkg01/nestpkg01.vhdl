library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity nestpkg01 is
  port (i : unsigned (7 downto 0); a, b, c, d, e : out unsigned (7 downto 0));
end;
architecture behav of nestpkg01 is
  subtype u8 is unsigned (7 downto 0);
  package p is
    constant c1 : natural := 3;
    function f (v : u8) return u8;
    package q is constant c2 : natural := c1 + 1; function g (v : u8) return u8; end q;
  end p;
  package body p is
    constant hid : u8 := x"55";
    package body q is function g (v : u8) return u8 is begin return v xor hid; end; end q;
    function f (v : u8) return u8 is begin return q.g (v) + c1; end;
  end p;
  package ins is new work.nestpkg01_gen generic map (t => u8, k => p.q.c2, "+" => "+");
  function addg generic (n : natural) parameter (v : u8) return u8 is begin return v + n; end;
  function add9 is new addg generic map (9);
  group gt is (signal <>);
  signal sg : u8;
  group g1 : gt (sg);
begin
  a <= p.f (i);
  process (i)
    package lp is function h (v : u8) return u8; end lp;
    package body lp is function h (v : u8) return u8 is begin return add9 (v); end; end lp;
    package lins is new work.nestpkg01_gen generic map (t => u8, k => 17, "+" => "+");
    variable v : u8;
  begin
    ins.add (o => v, i => i);
    b <= v;
    lins.add (o => v, i => lp.h (i));
    c <= v;
  end process;
  ins.add2 (o => sg, i => i);
  d <= sg;
  blk : block
    package bp is new work.nestpkg01_gen generic map (t => integer, k => 7, "+" => "+");
    signal x : integer range 0 to 511;
  begin
    process (all) variable y : integer; begin
      bp.add (to_integer (i), y); x <= y;
    end process;
    e <= to_unsigned (x mod 256, 8);
  end block;
end;
