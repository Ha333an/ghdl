library ieee;
use ieee.std_logic_1164.all;

entity param1 is
  port (clk, a, b, c : std_logic;
        v : std_logic_vector (4 downto 0));
end;

architecture behav of param1 is
begin
  default clock is rising_edge (clk);

  --  Boolean and const parameters.
  property p1 (boolean x; boolean y) is always (x -> next y);
  property p2 (boolean x, y) is always ((x and not y) -> next (x or y));
  property p3 (const n; const m; boolean x) is
    always (a = '1' -> next_a[n to m] (x));
  property p4 (const k; boolean x) is (x -> next[k] (b = '1'));
  property p5 (boolean x; const n) is always p4 (n, x);

  --  Several instances of the same declaration.
  a1 : assert p1 (a = '1', b = '1');
  a2 : assert p1 (b = '1', c = '1');
  a3 : assert p2 (a = '1', b = '1');
  a4 : assert p3 (1, 3, c = '1');
  a5 : assert p5 (a = '1', 2);
end behav;
