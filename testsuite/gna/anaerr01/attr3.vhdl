entity attr3 is
end attr3;

architecture behav of attr3 is
  subtype vec is bit_vector (3 downto 0);
  attribute total : natural;
  attribute total of vec : subtype is length * 2;
  constant c : natural := vec'total;
begin
end behav;
