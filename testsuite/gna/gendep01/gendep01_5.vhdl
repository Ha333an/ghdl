--  Composite subtypes as actuals of generic types.
package gendep01_5_pkg is
  type bva is array (natural range <>) of bit_vector;
  type rec is record a : integer; v : bit_vector; end record;
end;
package gendep01_5_gen is
  generic (type t; k : t);
  constant c : t := k;
end;
use work.gendep01_5_pkg.all;
entity gendep01_5 is end;
architecture a of gendep01_5 is
  package i1 is new work.gendep01_5_gen
    generic map (t => bva (0 to 1)(2 downto 0), k => ("001", "101"));
  package i2 is new work.gendep01_5_gen
    generic map (bva (0 to 1)(2 downto 0), ("001", "101"));
  package i3 is new work.gendep01_5_gen
    generic map (t => rec (v (1 to 2)), k => (1, "01"));
  package i4 is new work.gendep01_5_gen
    generic map (t => bva (open)(2 downto 0), k => ("001", "101"));
begin
  process begin
    assert i1.c (1) = "101" and i1.c'length = 2
      and i2.c = i1.c and i3.c.v = "01" and i4.c'length = 2 severity failure;
    report "done"; wait;
  end process;
end;
