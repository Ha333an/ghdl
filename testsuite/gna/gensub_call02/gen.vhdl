use work.gsub_pkg.all;
entity gen is end;
architecture a of gen is
  signal v : arr (1 to 3) := (others => 0);
begin
  g: for i in 1 to fz generate v (i) <= f1 (i); end generate;
 g2: if fz = 3 generate assert false report "gen" severity note; end generate;
  process
  begin
wait for 1 ns;
    assert v = (11, 12, 13) severity failure;
    report "ok"; wait;
  end process;
end;
