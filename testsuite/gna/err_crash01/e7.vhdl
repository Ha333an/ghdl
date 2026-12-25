library ieee; use ieee.std_logic_1164.all;
entity e7 is end;
architecture behav of e7 is
  constant c : std_logic := '1';
  constant b : boolean := rising_edge (c);
begin
  assert rising_edge (c);
end;
