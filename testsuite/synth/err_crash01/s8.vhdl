entity s8 is generic (n : natural := 9); port (a : bit; b : out bit_vector (7 downto 0)); end;
architecture rtl of s8 is
begin
  --  Range out of the bounds.
  b <= (n downto 2 => a);
end;
