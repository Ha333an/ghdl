library ieee;
use ieee.std_logic_1164.all;

package recresolv01_pkg is
  type sub_t is record
    v : bit;
    n : natural;
  end record;

  type bus_t is record
    d : std_ulogic_vector (3 downto 0);
    u : std_ulogic_vector;
    en : std_ulogic;
    n : natural;
    s : sub_t;
  end record;

  function sum (x : integer_vector) return integer;
  function wired_or (x : bit_vector) return bit;

  --  LRM08 6.3 Subtype declarations: record_resolution
  subtype res_bus_t is (d (resolved), u (resolved), en resolved, n sum,
                        s (v wired_or, n sum)) bus_t;
  subtype res_bus2_t is res_bus_t (u (1 downto 0));
  --  Resolution and constraint.
  subtype res_bus3_t is (u (resolved), n sum) bus_t (u (1 downto 0));
end recresolv01_pkg;

package body recresolv01_pkg is
  function sum (x : integer_vector) return integer is
    variable res : integer := 0;
  begin
    for i in x'range loop
      res := res + x (i);
    end loop;
    return res;
  end sum;

  function wired_or (x : bit_vector) return bit is
  begin
    return or x;
  end wired_or;
end recresolv01_pkg;

library ieee;
use ieee.std_logic_1164.all;
use work.recresolv01_pkg.all;

entity recresolv01 is
end;

architecture behav of recresolv01 is
  signal b : res_bus2_t;
  signal c : res_bus3_t;
begin
  b <= ("10ZZ", "Z1", 'Z', 3, ('0', 1));
  b <= ("ZZ01", "0Z", 'H', 4, ('1', 5)) after 1 ns;

  c.u <= "1Z";
  c.u <= "Z0";
  c.n <= 7;
  c.n <= 8;
  c.en <= '1';

  process
  begin
    wait for 2 ns;
    assert b.d = "1001" severity failure;
    assert b.u = "01" severity failure;
    assert b.en = 'H' severity failure;
    assert b.n = 7 severity failure;
    assert b.s = ('1', 6) severity failure;
    assert c.u = "10" severity failure;
    assert c.n = 15 severity failure;
    assert c.en = '1' severity failure;
    report "done";
    wait;
  end process;
end behav;
