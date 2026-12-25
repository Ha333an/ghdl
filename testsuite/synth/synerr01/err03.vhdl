entity err03 is port (a : natural range 0 to 7; o : out natural); end;
architecture behav of err03 is
  function f (v : natural) return natural is begin
    if v = 0 then return 1; else return f (v - 1) + 1; end if; end;
begin
  o <= f (a);
end;
