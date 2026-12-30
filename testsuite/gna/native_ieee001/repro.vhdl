--  "+" and "-" of ieee.numeric_std and the logical operators on two vectors of
--  ieee.std_logic_1164 are computed by the run-time: check values, bounds and
--  metavalues against references written in VHDL.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity repro is
end;

architecture behav of repro is
  function add (l, r : std_logic_vector; sgn, minus : boolean)
    return std_logic_vector is
  begin
    if sgn then
      if minus then
        return std_logic_vector (signed (l) - signed (r));
      end if;
      return std_logic_vector (signed (l) + signed (r));
    else
      if minus then
        return std_logic_vector (unsigned (l) - unsigned (r));
      end if;
      return std_logic_vector (unsigned (l) + unsigned (r));
    end if;
  end;

  constant c1 : unsigned (7 downto 0) := x"f0";
  signal s1 : unsigned (7 downto 0) := c1;
  signal s2 : unsigned (7 downto 0);
  signal s3 : signed (15 downto 0);
  signal s4 : signed (7 downto 0) := x"80";
begin
  s2 <= s1 + x"11";
  s3 <= s4 + signed'(x"ffff");

  process
    constant vals : string := "01LHUXZW-";
    variable seed : natural := 1;

    impure function rand (n : positive) return natural is
    begin
      seed := (seed * 1229 + 351) mod 65521;
      return seed mod n;
    end;

    impure function vec (len : natural; meta : boolean)
      return std_logic_vector
    is
      variable res : std_logic_vector (len - 1 downto 0);
      variable n : positive := 4;
    begin
      if meta then
        n := 9;
      end if;
      for i in res'range loop
        res (i) := std_logic'value ("'" & vals (1 + rand (n)) & "'");
      end loop;
      return res;
    end;

    procedure check (l, r : std_logic_vector; sgn, minus : boolean)
    is
      constant res : std_logic_vector := add (l, r, sgn, minus);
      variable size, c, a, b : natural := 0;
      variable bad : boolean := false;
      variable e : std_logic_vector (res'length - 1 downto 0);
      alias xl : std_logic_vector (l'length - 1 downto 0) is l;
      alias xr : std_logic_vector (r'length - 1 downto 0) is r;

      impure function bit_of (v : std_logic_vector; i : natural)
        return natural
      is
        variable j : natural := i;
      begin
        if i >= v'length then
          if not sgn then
            return 0;
          end if;
          j := v'length - 1;
        end if;
        case v (j) is
          when '0' | 'L' => return 0;
          when '1' | 'H' => return 1;
          when others => bad := true; return 0;
        end case;
      end;
    begin
      if l'length = 0 or r'length = 0 then
        assert res'length = 0 and res'left = 0 and res'right = 1
          report "bad null result" severity failure;
        return;
      end if;
      size := maximum (l'length, r'length);
      assert res'length = size and res'left = size - 1 and res'right = 0
        and not res'ascending
        report "bad bounds" severity failure;
      for i in 0 to size - 1 loop
        a := bit_of (xl, i);
        b := bit_of (xr, i);
        if minus then
          b := 1 - b;
          if i = 0 then
            c := 2;
          end if;
        end if;
        c := c / 2 + a + b;
        if c mod 2 = 1 then
          e (i) := '1';
        else
          e (i) := '0';
        end if;
      end loop;
      if bad then
        e := (others => 'X');
      end if;
      assert res = e report "bad value" severity failure;
    end;

    --  The operators on vectors, with those on elements as reference.
    procedure check_logic (l, r : std_logic_vector)
    is
      constant len : natural := l'length;
      alias xl : std_logic_vector (1 to len) is l;
      alias xr : std_logic_vector (1 to len) is r;

      procedure same (res : std_logic_vector; op : natural) is
        variable e : std_logic;
      begin
        assert res'length = len and res'left = 1 and res'right = len
          and res'ascending
          report "bad logic bounds" severity failure;
        for i in 1 to len loop
          case op is
            when 0 => e := xl (i) and xr (i);
            when 1 => e := xl (i) nand xr (i);
            when 2 => e := xl (i) or xr (i);
            when 3 => e := xl (i) nor xr (i);
            when 4 => e := xl (i) xor xr (i);
            when 5 => e := xl (i) xnor xr (i);
            when others => e := not xl (i);
          end case;
          assert res (i) = e report "bad logic value" severity failure;
        end loop;
      end;
    begin
      same (l and r, 0);
      same (l nand r, 1);
      same (l or r, 2);
      same (l nor r, 3);
      same (l xor r, 4);
      same (l xnor r, 5);
      same (not l, 6);
      same ("not" (l => l), 6);
      same ("xor" (r => r, l => l), 4);
    end;

    variable n : natural;
    --  All the pairs of values.
    variable p, q : std_logic_vector (0 to 80);
    variable acc : unsigned (31 downto 0) := (others => '0');
    variable wide : unsigned (100000 downto 0) := (others => '1');
    variable one : unsigned (100000 downto 0) := (others => '0');
  begin
    for i in 0 to 80 loop
      p (i) := std_logic'val (i / 9);
      q (i) := std_logic'val (i mod 9);
    end loop;
    check_logic (p, q);

    for i in 1 to 3000 loop
      check (vec (rand (70), rand (4) = 0), vec (rand (70), rand (4) = 0),
             rand (2) = 0, rand (2) = 0);
      n := rand (70);
      check_logic (vec (n, true), vec (n, true));
    end loop;

    --  Many calls and very wide operands.
    one (0) := '1';
    for i in 1 to 100000 loop
      acc := acc + to_unsigned (i mod 1000, 32) + 1;
    end loop;
    assert acc = 50050000 report "bad sum" severity failure;
    for i in 1 to 100 loop
      wide := wide + one;
    end loop;
    assert wide = 99 report "bad wide sum" severity failure;
    for i in 1 to 100 loop
      wide := wide - one;
    end loop;
    assert wide = unsigned'(100000 downto 0 => '1')
      report "bad wide difference" severity failure;

    wait for 1 ns;
    assert s2 = x"01" report "bad s2" severity failure;
    assert s3 = x"ff7f" report "bad s3" severity failure;
    report "done";
    wait;
  end process;
end behav;
