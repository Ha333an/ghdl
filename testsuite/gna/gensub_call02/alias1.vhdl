use work.gsub_pkg.all;
entity alias1 is end;
architecture a of alias1 is
  alias af is fz [return integer];
  alias af1 is f1 [integer return integer];
  alias ap is p [integer];
begin
  process
  variable v : integer := 1;
  begin
    assert af = 3 severity failure;
    assert af1 (1) = 11 severity failure;
ap (v);
    assert v = 3 severity failure;
    report "ok"; wait;
  end process;
end;
