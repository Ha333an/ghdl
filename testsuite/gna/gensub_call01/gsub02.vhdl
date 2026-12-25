entity gsub02 is end;
architecture a of gsub02 is
  signal s : integer := 7;
  function g generic (n : integer) parameter (v : integer) return integer is
  begin
    return v + n;
  end;
  impure function gi generic (n : integer) parameter (v : integer)
    return integer is
  begin
    return v + n + s;
  end;
  function f1 is new g generic map (1);
  function f2 is new gi generic map (2);
  function calls (v : integer) return integer is
    function f3 is new g generic map (3);
  begin
    return f1 (v) + f3 (v);
  end;
  impure function callsi (v : integer) return integer is
  begin
    return f2 (v);
  end;
begin
  process
  begin
    assert calls (10) = 24 severity failure;
    assert callsi (10) = 19 severity failure;
    report "ok";
    wait;
  end process;
end;
