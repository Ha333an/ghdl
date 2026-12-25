entity err04_sub is generic (procedure p (signal o : out bit; i : bit)); port (a : bit; o : out bit); end;
architecture behav of err04_sub is begin
  process (a) begin p (o, a); end process;
end;
entity err04 is port (a : bit; o, o2 : out bit); end;
architecture behav of err04 is
  signal s : bit;
  procedure q (signal o : out bit; i : bit) is begin o <= i xor s; end;
begin
  s <= not a; o2 <= s;
  inst : entity work.err04_sub generic map (p => q) port map (a, o);
end;
