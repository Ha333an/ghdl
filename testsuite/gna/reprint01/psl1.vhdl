library ieee;
use ieee.std_logic_1164.all;

entity psl1 is
  port (clk, rst, a, b, c : std_logic);
end;

architecture behav of psl1 is
  signal cnt : natural;
begin
  default clock is rising_edge (clk);

  --  Properties.
  a1 : assert always (a = '1') |=> (b = '1');
  a2 : assert always (a = '1' and b = '1') |-> next (c = '1');
  a3 : assert always {a = '1'; b = '1'} |=> {c = '1'[*2]; b = '1'[+]}
    report "a3" severity warning;
  a4 : assert always a = '1' -> next[3] (b = '1');
  a5 : assert always (a = '1' -> next_a[1 to 2] (b = '1')) abort rst = '1';
  a6 : assert always (a = '1' -> next_event (b = '1')[2] (c = '1'));
  a7 : assert never {a = '1' and b = '1'; [*0 to 2]; c = '1'};
  a8 : assert always (a = '1' -> (b = '1' until c = '1'));
  a9 : assert always {a = '1'; {b = '1' | c = '1'}; a = '1'[->2]} |-> c = '1';
  a10 : assert always {a = '1'; b = '1'} (c = '1');
  a11 : assert (a = '1') = (b = '1');
  a12 : assert always prev (cnt) + 1 = cnt or stable (a);

  c1 : cover {a = '1'; b = '1'[=2]} report "c1";
  c2 : cover {a = '1'};
  c3 : cover {{a = '1'; b = '1'} : {b = '1'; c = '1'}};
  r1 : restrict {rst = '1'; rst = '0'[*]};
  m1 : assume always (a = '1' -> eventually! b = '1');
end behav;
