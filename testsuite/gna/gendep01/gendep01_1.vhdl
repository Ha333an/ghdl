--  Generics that depend on other generics, in subprograms.
entity gendep01_1 is
end;

architecture behav of gendep01_1 is
  function outer generic (type t; k : t) parameter (x : t) return boolean is
    function f generic (w : natural; g : bit_vector (w - 1 downto 0);
                        type a; v : a)
      parameter (y : a) return boolean is
    begin
      assert g'length = w and g'left = w - 1 severity failure;
      assert g (0) = '1' and g (w - 1) = '1' severity failure;
      return y = v;
    end f;

    function f3 is new f generic map (3, "101", t, k);
    function f5 is new f
      generic map (w => 5, g => (4 | 0 => '1', others => '0'),
                   a => bit_vector (1 to 3), v => "011");
  begin
    return f3 (x) and f5 ("011");
  end outer;

  function oi is new outer generic map (integer, 7);
  function ob is new outer generic map (bit_vector (1 downto 0), "10");
begin
  process
  begin
    assert oi (7) and not oi (8) severity failure;
    assert ob ("10") and not ob ("11") severity failure;
    report "done";
    wait;
  end process;
end behav;
