entity s6 is generic (n : natural := 9); port (a : bit; b : out bit_vector (0 downto 0)); end;
architecture rtl of s6 is
begin
  --  Choice out of range.
  b <= (n => a);
end;
