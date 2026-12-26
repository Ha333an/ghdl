library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.fixed_pkg.all;

entity ieeeassert01 is
end;

architecture behav of ieeeassert01 is
  signal u, v : unsigned (3 downto 0);
  signal f : ufixed (3 downto -2);

  function chk (x : integer) return integer is
  begin
    assert x > 0 report "user function" severity warning;
    return x;
  end chk;
begin
  process
    variable n : integer;
  begin
    for i in 0 to 1 loop
      n := to_integer (u) + chk (-i);
      n := to_integer (f);
      if u > v then
        n := 1;
      end if;
      assert false report "user process" severity warning;
      wait for 1 ns;
    end loop;
    wait;
  end process;
end behav;
