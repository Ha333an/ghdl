library ieee;
use ieee.std_logic_1164.all;

entity err_param1 is
  port (clk, a, b, c : std_logic;
        v : std_logic_vector (4 downto 0));
end;

architecture behav of err_param1 is
begin
  default clock is rising_edge (clk);

  property p1 (const n; const m) is
    always (a = '1' -> next_a[n to m] (b = '1'));

  --  Bounds are reversed.
  a1 : assert p1 (3, 1);
end behav;
