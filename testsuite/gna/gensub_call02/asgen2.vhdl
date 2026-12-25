use work.gsub_pkg.all;
entity asgen2 is end;
architecture a of asgen2 is
  procedure g generic (procedure f (v : inout integer)) parameter (x : inout integer) is begin f (x); f (x); end;
  procedure h is new g generic map (p);
begin
  process
  variable v : integer := 0;
  begin
h (v);
    assert v = 4 severity failure;
    report "ok"; wait;
  end process;
end;
