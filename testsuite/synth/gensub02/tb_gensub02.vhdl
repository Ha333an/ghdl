entity tb_gensub02 is end;
use work.gensub02_pkg.all;
architecture a of tb_gensub02 is
  signal i, j, o, q, o2, q2 : rec;
  signal k, n, m, n2, m2 : integer range 0 to 255;
  signal e, ne, e2, ne2 : boolean;
begin
  dut : entity work.gensub02 port map (i, j, k, o, q, o2, q2, e, ne, e2, ne2, n, m, n2, m2);
  process begin
    i <= (3, 4); j <= (3, 7); k <= 100;
    wait for 1 ns;
    assert o = (6, 11) and o2 = o and q = (6, 8) and q2 = q severity failure;
    assert e and ne and not e2 and not ne2 severity failure;
    assert n = 200 and m = 200 and n2 = 200 and m2 = 200 severity failure;
    report "ok"; wait;
  end process;
end;
