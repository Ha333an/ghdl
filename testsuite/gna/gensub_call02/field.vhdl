use work.gsub_pkg.all;
entity field is end;
architecture a of field is
begin
  process
  begin
    assert fr.b = 8 severity failure;
    assert fr.a = 7 severity failure;
    report "ok"; wait;
  end process;
end;
