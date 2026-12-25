entity alias2 is
end alias2;

architecture behav of alias2 is
  signal v : bit_vector (31 downto 0);
  signal i : bit_vector (3 downto 0);
  alias a : bit_vector (15 downto 0) is v (i);
begin
end behav;
