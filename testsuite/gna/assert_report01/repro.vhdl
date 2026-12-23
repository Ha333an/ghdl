entity sub is
  generic (limit : natural);
  port (clk : bit; v : natural);
end sub;

architecture behav of sub is
  procedure check (n : natural) is
  begin
    assert n < 9 report "in procedure" severity warning;
  end check;
begin
  --  Concurrent assertion.
  conc : assert v < limit report "conc" severity warning;

  process (clk)
  begin
    if clk = '1' then
      assert v < 100;
      lab : assert v /= limit report "lab" severity note;
      assert v /= limit + 1 report "sev" severity error;
      check (v);
    end if;
  end process;
end behav;

entity repro is
end repro;

architecture behav of repro is
  signal clk : bit;
  signal v : natural;
begin
  clk <= not clk after 5 ns when now < 100 ns;
  v <= v + 1 when clk'event and clk = '1';

  g : for i in 1 to 2 generate
    dut : entity work.sub generic map (i * 4) port map (clk, v);
  end generate;

  final : postponed assert v < 1000;
end behav;
