library ieee;
use ieee.std_logic_1164.all;

entity zero1_sub is
  generic (g : natural; h : natural);
  port (clk, rst, a, b : std_logic;
        v, w : std_logic_vector (4 downto 0));
end;

architecture behav of zero1_sub is
  constant k : natural := g + h;
begin
  default clock is rising_edge (clk);

  sequence s1 is {{a = '1'}[*g]; b = '1'};
  property p1 (const n; boolean x) is
    always (x -> next[n + g] (v (n) = '1'));

  a1 : assert always (a = '1' -> next[g] (b = '1'));
  a2 : assert always {a = '1'; {b = '1'}[*g to k]} |=> {v (0) = '1'};
  a3 : assert always s1 |=> {v (1) = '1'};
  a4 : assert p1 (h, b);
  a5 : assert always (a = '1' -> next[2 * g] (b = '1')) abort rst = '1';
  c1 : cover {a = '1'; b[->k]};

  a7 : assert always {a = '1'; {b = '1'}[*0]; a = '1'} |=> {b = '1'};
  a8 : assert always {{a = '1'} : {b = '1'}[*0]} |=> {b = '1'};
  a9 : assert always {{a = '1'}[*g]} |=> {b = '1'};

  gen : for i in 1 to g generate
    a6 : assert always {{v (i) = '1'}[*i]} |=> {w (i) = '1'};
  end generate;
end behav;

library ieee;
use ieee.std_logic_1164.all;

entity zero1 is
  port (clk, rst, a, b : std_logic;
        v, w : std_logic_vector (4 downto 0));
end;

architecture behav of zero1 is
begin
  --  The same architecture with different numbers.
  u1 : entity work.zero1_sub generic map (0, 2)
    port map (clk, rst, a, b, v, w);
  u2 : entity work.zero1_sub generic map (1, 0)
    port map (clk, rst, a, b, v, w);
end behav;
