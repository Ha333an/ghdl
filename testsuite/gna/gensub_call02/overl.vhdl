use work.gsub_pkg.all;
entity overl is end;
architecture a of overl is
  function f1 (b : boolean) return integer is begin return 1; end;
  function f1 (x : real) return integer is begin return 2; end;
  use work.gsub_pkg.f1;
begin
  process
  begin
    assert work.gsub_pkg.f1 (1) = 11 severity failure;
    assert f1 (true) = 1 severity failure;
    report "ok"; wait;
  end process;
end;
