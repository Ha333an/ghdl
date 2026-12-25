use work.gsub_pkg.all;
entity oper is end;
architecture a of oper is
begin
  process
  variable r : rec := (1, 2);
  begin
r := r + (3, 4);
    assert r = (4, 6) severity failure;
r := work.gsub_pkg."+" (r, r);
    assert r.a = 8 severity failure;
    report "ok"; wait;
  end process;
end;
