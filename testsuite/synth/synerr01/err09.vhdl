library ieee;
use ieee.std_logic_1164.all;

entity err09 is
  port (clk, d : std_logic; q : out std_logic);
end;

architecture behav of err09 is
  --  The value of a signal is not known during elaboration.
  constant c : boolean := rising_edge (clk);
begin
  q <= d when c else '0';
end behav;
