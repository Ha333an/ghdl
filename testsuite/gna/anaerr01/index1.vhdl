entity index1 is
end index1;

architecture behav of index1 is
  type arr is array (real range <>) of natural;
  constant c : arr := (1, 2, 3);
begin
end behav;
