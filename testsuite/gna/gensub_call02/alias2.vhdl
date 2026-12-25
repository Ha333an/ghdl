use work.gsub_pkg.all;
entity alias2 is end;
architecture a of alias2 is
  alias af is fz [return integer];
 alias "-" is "+" [rec, rec return rec];
begin
  process
  begin
    assert af = 3 severity failure;
    assert rec'((1, 2)) - rec'(3, 4) = (4, 6) severity failure;
    report "ok"; wait;
  end process;
end;
