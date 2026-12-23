library ieee;
use ieee.std_logic_1164.all;

entity forall1 is
  port (clk, rst, a, b : std_logic;
        v, w : std_logic_vector (4 downto 0));
end;

architecture behav of forall1 is
begin
  default clock is rising_edge (clk);

  property p1 (boolean x) is
    forall i in {0 to 2}: always (x and v (i) = '1' -> next (w (i) = '1'));
  property p2 (const n) is always (v (n) = '1' -> next (w (n) = '1'));

  a1 : assert forall i in {0 to 4}: always (v (i) = '1' -> next (w (i) = '1'));
  a2 : assert forall i in {0, 2 to 3}:
    always (v (i) = '1' -> next[i + 1] (w (i + 1) = '1'));
  a3 : assert forall x in boolean: always (x = (a = '1') -> next (b = '1'));
  a4 : assert forall i in {0 to 1}: forall j in {i + 1 to 3}:
    always (v (i) = '1' and v (j) = '1' -> next (w (i) = '1'))
    abort rst = '1';
  a5 : assert forall i in {0 to 2}:
    always (v (i) = '1' -> next (w (i) = '1')) @falling_edge (clk);
  a6 : assert p1 (a = '1');
  a7 : assert forall i in {1 to 3}: p2 (i);
end behav;
