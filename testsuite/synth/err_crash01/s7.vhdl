entity s7 is port (d : boolean; q : out boolean); end;
architecture rtl of s7 is
begin
  process begin
    assert d;
    wait;
  end process;
  q <= d;
end;
