entity indiv2 is
  port (a : bit_vector (4 downto 0); r : out bit_vector (3 downto 0); rx : out bit);
end;
architecture x of indiv2 is
  procedure cp (signal i : bit_vector (4 downto 0);
                signal res : out bit_vector (4 downto 0)) is
  begin
    res <= i;
  end;
begin
  cp (a, res (3 downto 0) (4) => rx);
end;
