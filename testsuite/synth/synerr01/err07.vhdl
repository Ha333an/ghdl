entity err07 is
  port (clk : bit_vector (0 to 1); n : natural range 0 to 1;
        d : bit; q : out bit);
end;

architecture behav of err07 is
begin
  process (clk)
  begin
    if clk (-1)'event and clk (n) = '1' then
      q <= d;
    end if;
  end process;
end;
