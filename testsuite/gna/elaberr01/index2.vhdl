library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity index2 is
end;

architecture behav of index2 is
  constant c : unsigned (3 downto 0) := to_unsigned (3, 4);
  signal s : std_logic;
begin
  --  Index out of the bounds of the result of a function.
  s <= to_unsigned (1, 4)(16);
end behav;
