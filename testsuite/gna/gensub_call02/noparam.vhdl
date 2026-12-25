use work.gsub_pkg.all;
entity noparam is end;
architecture a of noparam is
begin
  process
  begin
    assert fz = 3 severity failure;
    assert fz + 1 = 4 severity failure;
    report "ok"; wait;
  end process;
end;
