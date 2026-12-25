use work.gsub_pkg.all;
entity resol is end;
architecture a of resol is
  signal s : fres integer := 0;
  subtype rt is fres integer;
  signal s2 : rt := 0;
begin
  s <= 3;
  s <= 4;
 s2 <= 5; s2 <= 7;
  process
  begin
wait for 1 ns;
    assert s = 7 severity failure;
    assert s2 = 12 severity failure;
    report "ok"; wait;
  end process;
end;
