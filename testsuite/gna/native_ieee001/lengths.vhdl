--  The logical operators of ieee.std_logic_1164 fail on different lengths.
library ieee;
use ieee.std_logic_1164.all;

entity lengths is
end;

architecture behav of lengths is
  signal a : std_logic_vector (3 downto 0) := "0101";
  signal b : std_logic_vector (2 downto 0) := "011";
  signal c : std_logic_vector (3 downto 0);
begin
  c <= a and b;
end behav;
