entity psl_vunit02 is
end psl_vunit02;

architecture behav of psl_vunit02 is
  signal tick, mango : bit;
begin
  tick <= '1' after 1 ns;
  mango <= tick;
end behav;
