entity npkg02 is end;
architecture a of npkg02 is
  package gpk is generic (n : integer);
    constant k : integer := n;
    function nf (v : integer) return integer;
  end;
  package body gpk is
    function nf (v : integer) return integer is begin return v + k; end;
  end;
  package ip is new gpk generic map (n => 1);
begin
  process
  begin
    assert ip.nf (3) = 4 severity failure; 
    report "ok"; wait;
  end process;
end;
