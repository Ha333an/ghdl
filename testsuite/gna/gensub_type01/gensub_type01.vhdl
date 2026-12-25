entity gensub_type01_sub is generic (w : natural := 5); port (o : out integer); end;
architecture a of gensub_type01_sub is
  package pk is generic (type t; v : integer);
    subtype st is t;
    type arr is array (natural range <>) of t;
    function len (x : t; f : integer) return integer;
  end;
  package body pk is
    function len (x : t; f : integer) return integer is variable a : arr (1 to 3) := (others => x);
    begin return a'length * f + v; end;
  end;
  package pi is new pk generic map (t => bit_vector (w downto 1), v => 1);
  signal s : pi.st;
  signal r : integer;
  procedure p generic (type t; d : integer) parameter (x : t; variable y : out t; n : out integer) is
    variable a : t := x;
    type rt is record e, f : t; end record;
    variable q : rt := (x, x);
  begin
    y := q.f; n := d;
  end;
  procedure pb is new p generic map (t => bit_vector (w downto 1), d => 7);
  subtype rng is integer range 0 to w;
  procedure pr is new p generic map (t => rng, d => 7);
begin
  o <= pi.len (s, s'length);
  process
    variable x, y : bit_vector (w downto 1);
    variable n, m : integer;
    procedure l (k : integer) is
      package pi is new pk generic map (t => bit_vector (k downto 1), v => 2);
      procedure pb is new p generic map (t => bit_vector (k downto 1), d => k);
      variable s : pi.st;
      variable y : bit_vector (k downto 1);
      variable n : integer;
    begin
      assert s'length = k and pi.len (s, 2) = 8 severity failure;
      s (1) := '1';
      pb (s, y, n);
      assert y (1) = '1' and n = k severity failure;
    end;
  begin
    x (2) := '1';
    pb (x, y, n);
    assert y = x and n = 7 severity failure;
    pr (3, m, n);
    assert m = 3 severity failure;
    l (3); l (9);
    wait;
  end process;
end;
entity gensub_type01 is end;
architecture a of gensub_type01 is
  signal o1, o2 : integer;
begin
  s1 : entity work.gensub_type01_sub port map (o1);
  s2 : entity work.gensub_type01_sub generic map (12) port map (o2);
  process begin
    wait for 1 ns;
    assert o1 = 16 and o2 = 37 severity failure;
    report "ok"; wait;
  end process;
end;
