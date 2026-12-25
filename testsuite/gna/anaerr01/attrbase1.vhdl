entity attrbase1 is
end;

architecture behav of attrbase1 is
  type vec3 is array (1 to 3) of integer;
  subtype uvec is vec3;
begin
  assert vec3'base'length = 3 severity failure;
  assert uvec'base'high = 3 severity failure;
end behav;
