package pkg is
  type count_t is record a : bit; count : bit_vector; end record;
  type nest_t is record c : count_t; b : bit; end record;
  type av is array (natural range <>) of bit_vector;
  type aav is array (natural range <>) of av;
  signal psig : count_t (count (4 downto 0));
  signal pav : av (0 to 1)(5 downto 0);
end package;

use work.pkg.all;
entity sub is
  generic (w : natural);
  port (p : in count_t (count (w - 1 downto 0));
        q : in av (0 to 1)(w downto 1));
end sub;

architecture behav of sub is
  signal loc : nest_t (c (count (w to 2 * w)));
  signal aloc : aav (0 to 1)(1 to 2)(w downto 0);
  signal s1 : p.count'subtype;
  signal s2 : q'element;
  signal s3 : loc.c.count'subtype;
  signal s4 : loc.c'subtype;
  signal s5 : aloc (0)(1)'subtype;
  signal s6 : aloc (0)'subtype;
begin
  g : for i in 0 to 1 generate
    signal t0 : bit_vector (i to i + 1);
    signal t1 : p.count'subtype;
    signal t2 : aloc (0)(1)'subtype;
    signal t3 : loc.c.count'subtype;
    signal t4 : psig.count'subtype;
  begin
    b : block
      signal u1 : loc.c'subtype;
      signal u2 : q'element;
      signal u3 : t0'subtype;
    begin
    end block;
  end generate;
end behav;

use work.pkg.all;
entity tb is
end tb;

architecture behav of tb is
  signal cnt : count_t(count(7 downto 0));
  signal va : av (0 to 1)(3 downto 0);
  signal t1 : cnt.count'subtype;
  signal t2 : va'element;
  signal t3 : va(0)'subtype;
  signal t4 : cnt.count'subtype := (others => '1');
  signal t5 : psig.count'subtype;
  signal t6 : pav (0)'subtype;
  signal p2 : count_t (count (1 downto 0));
  signal q2 : av (0 to 1)(2 downto 1);
begin
  dut2 : entity work.sub generic map (w => 2) port map (p2, q2);
  process
  begin
    t1 <= x"5a";
    wait for 1 ns;
    wait;
  end process;
end behav;
