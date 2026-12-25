entity unit1 is
  generic (elements : natural := 3);
end;
architecture a of unit1 is
  type arr is array (0 elements to -1) of bit;
begin
end;
