use work.gsub_pkg.all;
entity pall is end;
architecture a of pall is
  signal s, t : integer := 0;
begin
  process (all) begin t <= f1 (s) + fz; end process;
  process
  begin
wait for 1 ns; s <= 2; wait for 1 ns;
    assert t = 15 severity failure;
    report "ok"; wait;
  end process;
end;
