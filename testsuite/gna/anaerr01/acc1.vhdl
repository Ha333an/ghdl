entity acc1 is
end acc1;

architecture behav of acc1 is
  type bit_vector is access bit_vector;
  constant c : bit_vector (0 to 3) := (others => '0');
begin
end behav;
