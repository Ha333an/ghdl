use work.gsub_pkg.all;
entity noparam2 is end;
architecture a of noparam2 is
  constant c : integer := fz;
  constant c2 : integer := work.gsub_pkg.fz;
begin
  process
  begin
    assert c = 3 and c2 = 3 severity failure;
    report "ok"; wait;
  end process;
end;
