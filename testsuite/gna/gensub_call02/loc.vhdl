use work.gsub_pkg.all;
entity loc is end;
architecture a of loc is
begin
  process
    function lz is new gz generic map (9);
    function lz2 is new gz;
    procedure lp is new gpz generic map (3);
  begin
    assert lz = 9 and lz2 = 5 severity failure;
lp;
    assert cnt.get = 3 severity failure;
    report "ok"; wait;
  end process;
end;
