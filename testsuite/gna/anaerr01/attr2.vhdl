entity attr2 is
end attr2;

architecture behav of attr2 is
  constant w : natural := 4;
begin
  assert false report natural'image(0)'length (0 to w - 1);
end behav;
