package extname02_pkg is type pt is protected procedure inc; impure function get return integer; end protected; type r is record a : integer; b : bit_vector (3 downto 0); end record; type ra is array (natural range <>) of r; end;
package body extname02_pkg is type pt is protected body variable c : integer := 0; procedure inc is begin c := c + 1; end; impure function get return integer is begin return c; end; end protected body; end;
use work.extname02_pkg.all;
entity extname02_leaf is generic (id : integer := 0); port (p : inout bit); end; architecture a of extname02_leaf is
  signal v : ra (1 to 3) := (others => (id, "0101")); shared variable sv : pt; constant k : bit_vector (7 downto 0) := x"a5"; type e is (e1, e2);
  signal seen : integer := 0; signal cnt : natural := 0;
begin
  b1 : block begin b2 : block signal z : integer := 0; begin z <= <<signal ^.^.seen : integer>> + 1; end block; end block;
  seen <= <<signal ^.up : integer>> + id;
  process (<<signal .extname02.g(0).tick : bit>>) begin cnt <= cnt + 1; end process;
end;
use work.extname02_pkg.all;
entity extname02 is end; architecture x of extname02 is
  component leaf is generic (id : integer := 0); port (p : inout bit); end component;
  signal up2 : integer := 1000;
begin
  g : for i in 0 to 1 generate signal up : integer := 100 * (i + 1); signal pp, tick : bit; for all : leaf use entity work.extname02_leaf (a); begin l : leaf generic map (i) port map (pp); up <= up + 7 after 1 ns when now = 0 ns; tick <= '1' after 3 ns; end generate;
  process
    alias v0 is <<signal g(0).l.v : ra (1 to 3)>>; alias v1 is <<signal .extname02.g(1).l.v : ra (3 downto 1)>>;
    alias sv is <<variable g(1).l.sv : pt>>; alias k is <<constant g(0).l.k : bit_vector (0 to 7)>>; constant c : bit_vector := <<constant g(0).l.k : bit_vector>>;
    procedure chk (signal s : in ra; i : integer) is begin assert s (s'left).a = i report integer'image (s (s'left).a) severity failure; end;
  begin
    sv.inc; sv.inc; assert sv.get = 2 and <<variable g(0).l.sv : pt>>.get = 0 severity failure;
    assert k (0) = '1' and k (0 to 3) = x"a" and c'left = 7 severity failure;
    chk (v0, 0); chk (v1, 1); chk (<<signal g(1).l.v : ra>>, 1);
    wait for 0 ns; wait for 0 ns; wait for 0 ns; assert <<signal g(1).l.seen : integer>> = 201 severity failure; assert <<signal g(0).l.b1.b2.z : integer>> = 101 severity failure;
    v0 (2).b (1) <= force '1'; v1 (3).a <= force 55; wait for 0 ns; wait for 0 ns; assert <<signal g(0).l.v : ra>> (2).b = "0111" and <<signal g(1).l.v : ra (1 to 3)>> (1).a = 55 report "f" severity failure;
    v0 (2).b (1) <= release; wait on <<signal g(0).tick : bit>>; assert now = 3 ns severity failure; wait for 0 ns; wait for 0 ns; assert <<signal g(1).l.cnt : natural>> = 2 severity failure;
    report "done"; wait;
  end process;
end;
