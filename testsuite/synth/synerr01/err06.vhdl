entity err06 is port (a, clk : bit; o : out bit_vector (3 downto 0)); end;
architecture behav of err06 is begin
  process
    variable n : natural := 0;
  begin
    for i in 0 to 3 loop
      o (i) <= a;
      exit when a = '1' ;
    end loop;
    wait until clk = '1';
  end process;
end;
