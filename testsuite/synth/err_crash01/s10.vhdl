entity s10 is
  port (a : bit_vector (3 downto 0); r : out bit_vector (3 downto 0); rx : out bit);
end;
architecture rtl of s10 is
  procedure cp (inp : bit_vector; signal res : out bit_vector) is
  begin
    res <= '0' & inp;
  end cp;
begin
  --  Direction mismatch.
  cp (a, res (3 downto 0) => r, res (4) => rx);
end;
