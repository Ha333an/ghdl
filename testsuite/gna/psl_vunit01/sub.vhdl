entity sub is
  port (clk : in bit; q : out bit);
end sub;
architecture a1 of sub is
  signal s : bit := '0';
begin
  s <= not s when rising_edge (clk);
  q <= s;
end a1;
architecture a2 of sub is
begin
  q <= '1';
end a2;
