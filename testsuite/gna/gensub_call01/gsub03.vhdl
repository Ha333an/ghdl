entity gsub03 is end;
architecture a of gsub03 is
  signal s, t, r1, r2, r3 : integer := 0;
  impure function g generic (n : integer) return integer is
  begin
    return s + n;
  end;
  procedure p generic (n : integer) parameter (signal o : out integer) is
  begin
    o <= t + n;
  end;
  function g1 is new g generic map (1);
  procedure p2 is new p generic map (2);
  impure function h return integer is
  begin
    return g1 * 10;
  end;
begin
  process (all)
  begin
    r1 <= g1;
  end process;
  process (all)
  begin
    p2 (r2);
  end process;
  process (all)
  begin
    r3 <= h;
  end process;
  process
  begin
    wait for 1 ns;
    assert r1 = 1 and r2 = 2 and r3 = 10 severity failure;
    s <= 5;
    t <= 6;
    wait for 1 ns;
    assert r1 = 6 and r2 = 8 and r3 = 60 severity failure;
    report "ok";
    wait;
  end process;
end;
