library ieee;
use ieee.std_logic_1164.all;

entity param1 is
end param1;

architecture behav of param1 is
  signal clk : std_logic := '0';
  signal req : std_logic_vector (0 to 7) := "01000100";
  signal ack : std_logic_vector (0 to 7) := "00010001";
  signal v : std_logic_vector (3 downto 0) := "0001";
  signal i : natural := 0;
  signal r, a : std_logic := '0';
begin
  clk <= not clk after 5 ns when now < 200 ns;

  process (clk)
  begin
    if rising_edge (clk) then
      r <= req (i mod 8);
      a <= ack (i mod 8);
      v <= v (2 downto 0) & v (3);
      i <= i + 1;
    end if;
  end process;

  -- psl default clock is rising_edge (clk);

  -- psl property handshake (boolean x, y; const n) is
  --   always (x -> next[n] (y));
  -- psl sequence rep (boolean b; const n) is {b; (not b)[*n]};
  -- psl property seq_then (sequence s; property p) is always {s} |=> p;

  -- psl hs2 : assert handshake (r = '1', a = '1', 2);
  -- psl rep1 : assert always rep (r = '1', 2) |-> {a = '1'};
  -- psl sequence two is {v(0) = '1'; v(1) = '1'};
  -- psl st1 : assert seq_then (two, v(2) = '1');
  -- psl one1 : assert always (onehot (v) and countones (v) = 1);

  -- psl ring : assert forall k in {0 to 2} :
  --   always (v (k) = '1' -> next (v (k + 1) = '1'));
  -- psl ringp : assert forall k in {1 to 3} :
  --   always (v (k) = '1' and i > 1 -> prev (v (k - 1)) = '1');
  -- psl cov1 : cover rep (r = '1', 2);
end behav;
