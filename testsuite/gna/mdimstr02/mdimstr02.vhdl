entity mdimstr02 is
end;

architecture behav of mdimstr02 is
  type st is (a, b, c);
  type m1 is array (st, boolean) of character;
  constant k1 : m1 := (a => "xy", b => ('p', 'q'),
                       c => (true => 'T', false => 'F'));

  type m2 is array (natural range <>, natural range <>) of bit;
  constant k2 : m2 (0 to 1, 3 downto 0) := ("0010", "0111");

  type m3 is array (0 to 1, 0 to 1, 1 to 3) of character;
  constant k3 : m3 := (("abc", "def"), others => ("ghi", "jkl"));

  --  Locally static uses.
  signal s : bit_vector (0 to character'pos (k3 (1, 0, 2)) - 100);
begin
  process
    variable i : natural := 1;
  begin
    assert k1 (a, false) = 'x' and k1 (a, true) = 'y' severity failure;
    assert k1 (b, true) = 'q' and k1 (c, false) = 'F' severity failure;
    assert k2 (0, 1) = '1' and k2 (0, 0) = '0' severity failure;
    assert k2 (1, 3) = '0' and k2 (1, 2) = '1' severity failure;
    assert k2 (i, 3) = '0' and k2 (i - 1, i) = '1' severity failure;
    assert k3 (0, 1, 3) = 'f' and k3 (1, 1, 1) = 'j' severity failure;
    assert s'length = 5 severity failure;
    case 'h' is
      when k3 (1, 0, 2) => null;
      when others => assert false severity failure;
    end case;
    wait;
  end process;
end;
