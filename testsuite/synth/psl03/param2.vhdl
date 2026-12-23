library ieee;
use ieee.std_logic_1164.all;

entity param2 is
  port (clk, a, b, c : std_logic;
        v : std_logic_vector (4 downto 0));
end;

architecture behav of param2 is
begin
  default clock is rising_edge (clk);

  --  Sequence and property parameters.
  sequence s1 (boolean x; boolean y) is {x; y};
  --  Actuals are swapped.
  sequence s2 (boolean x; boolean y) is {s1 (y, x); not x};
  property q1 is (a = '1' -> next (b = '1'));
  property p1 (sequence s; boolean y) is always ({s; s} |=> y);
  property p2 (property q) is always (c = '1' -> next q);

  a1 : assert p1 (s2 (a = '1', b = '1'), c = '1');
  a2 : assert p2 (q1);
  a3 : assert p2 (a = '1');
  c1 : cover {s2 (a = '1', b = '1')};
end behav;
