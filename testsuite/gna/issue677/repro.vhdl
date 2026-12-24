package gen_pkg is
  generic (n : natural);
  type bus_t is array (0 to n - 1) of bit;
  function f (val : bus_t) return natural;
end gen_pkg;

package body gen_pkg is
  function f (val : bus_t) return natural is
  begin
    return n;
  end f;
end gen_pkg;

package pkg4 is new work.gen_pkg generic map (n => 4);
package pkg8 is new work.gen_pkg generic map (n => 8);

entity repro is
end repro;

architecture behav of repro is
  signal s4 : work.pkg4.bus_t;
  signal s8 : work.pkg8.bus_t;
begin
  s8 <= s4;
  assert work.pkg8.f (s4) = 4;
end behav;
