entity sigattr01 is end;
architecture a of sigattr01 is
  type rec is record a : bit; b : bit_vector (0 to 7); end record;
  type arr is array (natural range <>) of rec;
  signal s : bit_vector (0 to 7) := x"12";
  signal r : rec := ('1', x"12");
  signal m : arr (0 to 1) := (others => ('1', x"12"));
begin
  process variable k : natural := 3; begin
    s <= x"34"; r <= ('0', x"34"); m (1) <= ('0', x"34");
    wait for 1 ns;
    s <= x"56"; r <= ('1', x"56"); m (1) <= ('1', x"56");
    wait for 1 ns;
    assert s'last_value (k) = '1' severity failure;
    assert s'last_value (k to k + 1) = "10" severity failure;
    assert s'driving_value (0 to 3) = x"5" severity failure;
    assert s'driving_value (k) = '1' severity failure;
    assert r'last_value.a = '0' severity failure;
    assert r'last_value.b = x"34" severity failure;
    assert r'last_value.b (0 to 3) = x"3" severity failure;
    assert r'driving_value.b (0 to 3) = x"5" severity failure;
    assert m'last_value (1).b (0 to 3) = x"3" severity failure;
    assert m (1)'last_value.b (k) = '1' severity failure;
    assert m (1).b'last_value (k) = '1' severity failure;
    assert r'delayed (1 ns).b (0 to 3) = x"5" severity failure;
    assert r'delayed.a = '1' severity failure;
    wait;
  end process;
end;
