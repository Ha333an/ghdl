--  Individual association of subprogram parameters.
package indassoc01_pkg is
  type rec is record
    a : integer;
    v : bit_vector (0 to 2);
  end record;
  type urec is record
    a : integer;
    v : bit_vector;
  end record;
  type bva is array (natural range <>) of bit_vector;
end;

use work.indassoc01_pkg.all;
entity indassoc01 is
end;

architecture behav of indassoc01 is
  signal sa, sb : integer := 3;
  signal sv, sw : bit_vector (3 downto 1) := "101";
  signal s2 : bit_vector (3 downto 2) := "10";
  signal s1 : bit := '1';

  --  Unconstrained elements: the bounds come from the actuals.
  procedure vproc (f : inout urec; g : inout bva; h : in urec) is
  begin
    assert f = (3, "101") and h.v'length = 2 severity failure;
    assert g'length = 2 and g (1) = "01" severity failure;
    f := (4, "011");
    g (0) := g (1);
    g (1) := h.v;
  end vproc;

  procedure sproc (signal f : in urec; signal g : out urec;
                   signal h : in bva) is
  begin
    assert f = (3, "101") severity failure;
    assert h (0) = "101" and h (1) = "101" severity failure;
    g <= (7, "010");
    wait for 1 ns;
    assert f.v = "101" severity failure;
    assert h (1) = "010" severity failure;
  end sproc;

  --  Slices of an element.
  procedure sslice (signal f : in rec; signal g : out rec) is
  begin
    assert f = (3, "110") severity failure;
    g <= (8, "001");
  end sslice;

  --  Slices, in a function.
  procedure vslice (f : out bit_vector (3 downto 0)) is
  begin
    f := "1001";
  end vslice;

  function func return boolean is
    variable a : bit_vector (0 to 1);
    variable b, c : bit;
  begin
    vslice (f (3 downto 2) => a, f (1) => b, f (0) => c);
    return a = "10" and b = '0' and c = '1';
  end func;

  signal t2 : bit_vector (0 to 1);
  signal t1 : bit;
begin
  process
    variable a, c : integer := 3;
    variable v : bit_vector (3 downto 1) := "101";
    variable w, x, y : bit_vector (0 to 1) := "01";
  begin
    y := "11";
    vproc (f.a => a, f.v => v, g (0) => w, g (1) => x, h.a => c, h.v => y);
    assert a = 4 and v = "011" and w = "01" and x = "11" severity failure;

    sproc (f.a => sa, f.v => sv, g.a => sb, g.v => sw,
           h (0) => sv, h (1) => sw);
    assert sb = 7 and sw = "010" severity failure;

    sslice (f.v (1 to 2) => s2, f.a => sa, f.v (0) => s1,
            g.v (0 to 1) => t2, g.a => sb, g.v (2) => t1);
    wait for 1 ns;
    assert sb = 8 and t2 = "00" and t1 = '1' severity failure;

    assert func severity failure;
    report "done";
    wait;
  end process;
end behav;
