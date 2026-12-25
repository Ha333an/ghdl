use work.gsub_pkg.all;
entity conc is end;
architecture a of conc is
  signal s : integer;
  signal t : integer := 1;
begin
  s <= fz + f1 (t);
  process
  begin
wait for 1 ns;
    assert s = 14 severity failure;
t <= 5; wait for 1 ns;
    assert s = 18 severity failure;
    report "ok"; wait;
  end process;
end;
