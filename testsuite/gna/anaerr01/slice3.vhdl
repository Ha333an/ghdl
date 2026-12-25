entity slice3 is
end slice3;

architecture behav of slice3 is
  procedure p (n : natural) is
  begin
  end p;
begin
  p (positive range 7 to 11);
end behav;
