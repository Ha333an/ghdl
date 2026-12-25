entity aggr3 is
end;
architecture a of aggr3 is
  type rec is record a, b : character; end record;
  constant my_rec : rec := "ab";
  signal s : character;
  procedure check (r : rec) is
  begin
  end;
begin
  process
  begin
    check ((my_rec => 'e', b => 'a'));
    s <= ((index => '1'));
    wait;
  end process;
end;
