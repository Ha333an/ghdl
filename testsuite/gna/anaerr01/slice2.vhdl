entity slice2 is
end slice2;

architecture behav of slice2 is
begin
  assert positive (positive range 7 to 11) = "world";
end behav;
