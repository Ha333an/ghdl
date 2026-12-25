use work.gsub_pkg.all;
entity conv is end;
architecture a of conv is
  component c is port (i : integer; o : out integer); end component;
 signal a1 : integer := 1; signal b1, b2 : integer;
begin
  b: block port (i : integer; o : out integer); port map (i => f1 (a1), f1 (o) => b1); begin o <= i; end block;
  process
  begin
wait for 1 ns;
    assert b1 = 21 severity failure;
pz;
    assert cnt.get = 2 severity failure;
    report "ok"; wait;
  end process;
end;
