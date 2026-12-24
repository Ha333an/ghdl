entity ops is end;
architecture behav of ops is
  type t is (x, y);
  signal b : bit_vector (1 to 3); signal n : integer; signal s : t;
begin
  process begin
    assert - s = s;
    assert b + 1 = b;
    assert (s and n) = n;
    n <= n + 1.5;
    wait;
  end process;
end;
