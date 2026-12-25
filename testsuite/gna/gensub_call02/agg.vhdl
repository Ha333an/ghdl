use work.gsub_pkg.all;
entity agg is end;
architecture a of agg is
begin
  process
  variable r : rec; variable a : arr (0 to 2);
  begin
r := (a => fz, b => f1 (fz));
    assert r = (3, 13) severity failure;
a := (fz, fz, others => f1 (0));
    assert a = (3, 3, 10) severity failure;
(r.a, r.b) := fr;
    assert r = (7, 8) severity failure;
    report "ok"; wait;
  end process;
end;
