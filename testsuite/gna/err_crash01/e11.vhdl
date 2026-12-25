entity e11 is end;
architecture behav of e11 is
  type ft is file of bit;
  --  Resolution not allowed.
  file f : ft ft;
begin
end;
