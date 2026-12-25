library ieee; use ieee.std_logic_1164.all;
entity e15 is port (clk, a : std_logic); end;
architecture behav of e15 is
begin
  --  No label for a default clock.
  l1 : default clock is rising_edge (clk);
  a1 : assert always a;
end;
