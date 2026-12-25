use work.gsub_pkg.all;
entity index is end;
architecture a of index is
begin
  process
  begin
    assert fa (2)(3) = 6 severity failure;
    assert fa (2)(2 to 3) = (4, 6) severity failure;
    report "ok"; wait;
  end process;
end;
