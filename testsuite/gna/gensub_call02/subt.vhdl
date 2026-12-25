use work.gsub_pkg.all;
entity subt is end;
architecture a of subt is
  signal v : arr (0 to fz) := (others => 1);
  subtype st is integer range fz to f1 (1);
begin
  process
  begin
    assert v'length = 4 and st'low = 3 and st'high = 11 severity failure;
    report "ok"; wait;
  end process;
end;
