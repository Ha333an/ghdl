entity e17 is port (inp : bit_vector (3 downto 0); o : out boolean); end;
architecture behav of e17 is
begin
  --  The parameter is not a time.
  o <= inp'delayed (1)(0) = '0';
end;
