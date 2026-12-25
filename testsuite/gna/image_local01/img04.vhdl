entity img04 is end;
architecture a of img04 is
  procedure p (n : integer) is
    package pk is
      type e is (red, green, blue);
      type ph is range 0 to 1000 units u; k = 10 u; end units;
      function im (v : natural) return string;
    end;
    package body pk is
      type e1 is (aa, bb, cc);
      type ph1 is range 0 to 1000 units u1; k1 = 10 u1; end units;
      function im (v : natural) return string is
       begin return e1'image (e1'val (v)) & ph1'image (v * k1); end;
    end;
    package gk is generic (m : integer);
      type e is (one, two, three);
      type ph is range 0 to 1000 units u; k = 10 u; end units;
      function im (v : e) return string;
    end;
    package body gk is
      type e1 is (aa, bb, cc);
      type ph1 is range 0 to 1000 units u1; k1 = 10 u1; end units;
      function im (v : e) return string is begin
        return e'image (v) & integer'image (m) & e1'image (e1'val (m)) & ph1'image (m * k1) & ph'image (m * k); end;
    end;
    package ik is new gk generic map (m => n);
    use pk.all;
    type prot is protected
      impure function get (n : natural) return string;
    end protected;
    type prot is protected body
      type e1 is (aa, bb, cc);
      type ph1 is range 0 to 1000 units u1; k1 = 10 u1; end units;
      impure function get (n : natural) return string is
       begin return e1'image (e1'val (n)) & ph1'image (n * k1); end;
    end protected body;
    variable v : prot;
  begin
    assert e'image (green) = "green" severity failure;
    assert ph'image (2 k) = "20 u" severity failure;
    assert pk.im (2) = "cc20 u1" severity failure;
    assert ik.im (ik.two) = "two2cc20 u120 u" severity failure;
    assert ik.e'image (ik.three) = "three" severity failure;
    assert ik.ph'image (ik.k) = "10 u" severity failure;
    assert v.get (1) = "bb10 u1" severity failure;
  end;
begin
 process begin
 p (2); p (2); report "ok"; wait;
  end process;
end;
