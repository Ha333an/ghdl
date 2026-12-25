entity img01 is end;
architecture a of img01 is
  procedure p (n : integer) is
    package pk is
      type e is (red, green, blue);
      type r is record a : e; b : integer; end record;
      type ph is range 0 to 1000 units u; k = 10 u; end units;
    end;
    package gk is generic (m : integer);
      type e is (one, two, three);
      function im (v : e) return string;
    end;
    package body gk is
      function im (v : e) return string is begin return e'image (v) & integer'image (m); end;
    end;
    package ik is new gk generic map (m => n);
    use pk.all;
  begin
    assert e'image (green) = "green" severity failure;
    assert ph'image (2 k) = "20 u" severity failure;
    assert e'value ("blue") = blue severity failure;
    assert ik.im (ik.two) = "two" & integer'image (n) severity failure;
    assert ik.e'image (ik.three) = "three" severity failure;
  end;
begin
  process begin
    p (3); p (-4);
    report "ok"; wait;
  end process;
end;
