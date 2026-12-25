entity err05 is port (a : bit_vector (3 downto 0); o : out natural); end;
architecture behav of err05 is begin
  process (a) variable i : natural; begin
    i := 0;
    while a (i) = '0' loop i := i + 1; end loop;
    o <= i;
  end process;
end;
