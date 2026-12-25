entity alias1 is end;
architecture a of alias1 is
  constant l : positive := 9 + now / 1 ns;
  signal s : bit_vector (31 downto 0);
  alias a : bit_vector (l - 1 downto 2) is s (l - 1 downto 0);
begin a (2) <= '1'; end;
