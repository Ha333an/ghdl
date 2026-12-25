library ieee;
use ieee.numeric_bit.all;
entity e16 is end;
architecture behav of e16 is
begin
  assert rising_edge ('1');
  assert falling_edge (true);
end;
