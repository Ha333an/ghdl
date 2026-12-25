entity read1 is
end;

architecture behav of read1 is
  component c is
  end component;
  attribute a : integer;
  signal x, y : bit;
begin
  lab : (x, y) <= read1;
  (x, y) <= behav;
  (x, y) <= lab;
  (x, y) <= c;
  (x, y) <= a;
  (x, y) <= work;
  (x, y) <= bit;
  (x, y) <= p1;
  p1 : process
  begin
    l : loop
      (x, y) <= l;
      (x, y) <= p1;
    end loop l;
  end process;
end behav;
