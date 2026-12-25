entity attr4 is
end;
architecture a of attr4 is
  signal s : bit_vector (1 to 3);
begin
  assert s'integer = 1;
  assert to_hstring ((1)) = "1";
end;
