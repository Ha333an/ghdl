use work.gsub_pkg.all;
entity procz is end;
architecture a of procz is
begin
  pz;
  process
  begin
wait for 1 ns; pz;
    assert cnt.get = 4 severity failure;
    report "ok"; wait;
  end process;
end;
