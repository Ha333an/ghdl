entity gsub01 is end;
architecture a of gsub01 is
  signal clk : bit;
  signal n : integer := 0;
  procedure gw generic (n : positive) parameter (signal c : bit) is
  begin
    for i in 1 to n loop
      wait until c = '1';
    end loop;
  end;
  procedure w2 is new gw generic map (n => 2);
  procedure outer (signal c : bit; signal r : inout integer) is
  begin
    w2 (c);
    r <= r + 1;
    w2 (c);
    r <= r + 1;
  end;
begin
  clk <= not clk after 5 ns when now < 100 ns;
  process
  begin
    outer (clk, n);
    wait for 0 ns;
    assert now = 35 ns and n = 2 report time'image (now) severity failure;
    w2 (clk);
    assert now = 55 ns severity failure;
    report "ok"; wait;
  end process;
end;
