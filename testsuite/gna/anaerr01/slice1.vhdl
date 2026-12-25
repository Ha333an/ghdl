entity slice1 is
end slice1;

architecture behav of slice1 is
  constant msg : string := "hello world";
begin
  assert msg (positive range 7 to 11);
end behav;
