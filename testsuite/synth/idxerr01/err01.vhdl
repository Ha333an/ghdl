entity err01 is port (i : bit; o : out boolean); end;
architecture a of err01 is
  type t is array (natural range <>) of bit_vector;
begin
  process (i)
    variable s2 : t (2 to 2)(2 downto 0);
  begin
    s2 (0)(0) := i; o <= s2 (2)(0) = '1';
  end process;
end;
