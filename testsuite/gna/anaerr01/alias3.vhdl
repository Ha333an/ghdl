entity alias3 is end;
architecture a of alias3 is
  signal v : bit_vector (3 downto 0);
  alias av : bit_vector (av'length - 1 downto 0) is v;
begin
end;
