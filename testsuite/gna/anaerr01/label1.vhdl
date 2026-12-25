entity label1 is end;
architecture a of label1 is
  component c is end component;
  signal s : bit;
begin
  s : c;
  s <= '1';
end;
