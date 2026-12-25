entity conf1 is
end conf1;

architecture behav of conf1 is
  component comp is
  end component;

  for inst : comp use configuration behav;
begin
  inst : comp;
end behav;
