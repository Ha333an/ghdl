entity sigattr02 is end;
architecture a of sigattr02 is
  type rec is record a : bit; b : bit_vector (0 to 7); end record;
  signal r : rec := ('1', x"12");
  signal d : rec; signal q, z : bit; signal v : bit_vector (0 to 3);
begin
  d <= r'delayed;
  q <= r'delayed (1 ns).a;
  v <= r'delayed (1 ns).b (4 to 7);
  z <= r'delayed.b (6);
  process begin
    r <= ('0', x"34"); wait for 1 ns;
    assert q = '1' and v = x"2" severity failure;
    wait for 1 ns;
    assert q = '0' and v = x"4" and z = '0' and d = ('0', x"34") severity failure;
    wait on r'delayed.a for 1 ns;
    wait;
  end process;
end;
