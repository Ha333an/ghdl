--  Deep but finite recursion.
entity recurs02_sub is
  generic (n : natural);
  port (i : bit; o : out bit);
end;
architecture behav of recurs02_sub is
begin
  g : if n = 0 generate
    o <= i;
  else generate
    signal t : bit;
  begin
    inst : entity work.recurs02_sub generic map (n - 1) port map (i, t);
    o <= t;
  end generate;
end;
entity recurs02 is end;
architecture behav of recurs02 is
  signal i, o : bit;
begin
  inst : entity work.recurs02_sub generic map (200) port map (i, o);
  process begin
    i <= '1';
    wait for 1 ns;
    assert o = '1' severity failure;
    wait;
  end process;
end;
