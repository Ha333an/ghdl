use work.gsub_pkg.all;
entity asgen is end;
architecture a of asgen is
  function g generic (function f (v : integer) return integer) return integer is begin return f (1); end;
  function h is new g generic map (f1);
  package gp is generic (function f (v : integer) return integer); constant c : integer := f (2); end;
  package ip is new gp generic map (f1);
begin
  process
  begin
    assert h = 11 severity failure;
    assert ip.c = 12 severity failure;
    report "ok"; wait;
  end process;
end;
