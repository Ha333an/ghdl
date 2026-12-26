--  Sequences that never match: some states of the automaton are not reached.
entity pslnever01 is
  port (clk : in bit;
        a, b, c : in boolean);
end pslnever01;

architecture behav of pslnever01 is
begin
  -- psl default clock is (clk'event and clk = '1');

  -- psl c1 : cover {{a} && {b[*2]}; b};
  -- psl c2 : cover {true[*2]; {{b} && {(not a)[*3]}}; c; c[*2 to 3]};
  -- psl c3 : cover {{a[*3]} && {b[*1 to 2]}; {{a[*3]} & {c}}};
  -- psl c4 : cover {a; b};
  -- psl r1 : restrict {{a[*]} | {{{a} && {b[*2]}}; b}};
  -- psl a1 : assert never {{a} && {b[*2]}; b};
end behav;
