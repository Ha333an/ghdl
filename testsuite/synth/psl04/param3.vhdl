library ieee;
use ieee.std_logic_1164.all;

entity param3 is
  port (clk, rst, a, b : std_logic;
        v, w : std_logic_vector (4 downto 0));
end;

architecture behav of param3 is
begin
  default clock is rising_edge (clk);

  --  Parameters within HDL expressions.
  property p1 (boolean x; boolean y) is always ((x xor y) -> next y);
  property p2 (const n) is always (v (n) = '1' -> next[n + 1] (w (4 - n) = '1'));
  property p3 (const n) is
    always (v (n downto 0) = w (n downto 0) -> next (prev (v (n)) = w (n)));
  --  Through another declaration.
  property q4 (boolean x; const n) is ((x xor v (n) = '1') -> next[n] (x));
  property p4 (boolean x; const n) is always q4 (not x, n + 1);

  a1 : assert p1 (a = '1', b = '1');
  a2 : assert p1 (a = '1' and b = '1', not (a = '1'));
  a3 : assert p2 (1);
  a4 : assert p2 (2);
  a5 : assert p3 (2);
  a6 : assert p4 (a = '1', 1);
end behav;
