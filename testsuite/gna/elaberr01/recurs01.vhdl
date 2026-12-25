--  Infinite recursion.
entity recurs01 is
  port (i : in boolean);
end;
architecture behav of recurs01 is
  signal s : boolean;
begin
  inst : entity work.recurs01 port map (i => s);
end;
