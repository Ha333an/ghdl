--  Individual association of generics with unconstrained elements.
package gendep01_4_pkg is
  type bva is array (natural range <>) of bit_vector;
end;

use work.gendep01_4_pkg.all;
entity gendep01_4_sub is
  generic (g : bva);
end;

architecture behav of gendep01_4_sub is
begin
  assert g'length = 2 and g'element'length = 3 severity failure;
  assert g (0) = "001" and g (1) = "101" severity failure;
end behav;

entity gendep01_4 is
end;

architecture behav of gendep01_4 is
  use work.gendep01_4_pkg.all;
  function f generic (g : bva) parameter (n : natural) return boolean is
  begin
    return g (n) = "110" and g'length = 2;
  end f;
  function fi is new f generic map (g (0) => "001", g (1) => "110");
begin
  u : entity work.gendep01_4_sub
    generic map (g (0) => "001", g (1) => "101");

  process
  begin
    assert fi (1) and not fi (0) severity failure;
    report "done";
    wait;
  end process;
end behav;
