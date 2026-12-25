package decl1_gen is
  generic (type t; c : natural);
  type t_arr is array (natural range <>) of t;
end decl1_gen;

package decl1_gen2 is
  generic (c : natural := 3);
  constant k : natural := c;
end decl1_gen2;

package decl1_inst is new work.decl1_gen2;

entity decl1_sub is
  generic (g : natural := 2);
  port (i : bit := '0');
end;

architecture behav of decl1_sub is
begin
end behav;

entity decl1 is
end;

architecture behav of decl1 is
  package pkg1 is
    generic (c : natural);
    generic map (c => 5);

    function f return natural;
  end pkg1;

  package body pkg1 is
    function f return natural is
    begin
      return c;
    end f;
  end pkg1;

  signal v : bit_vector (0 to 3);
  signal e : v'element;
begin
  assert (2**3)**2 = 64;
  assert (1 + 1) * 1 = 2;
  assert (e = '0') = (v = "0000");

  i1 : entity work.decl1_sub generic map (open);

  process
    variable z : v'element;
  begin
    z := e;
    wait;
  end process;
end behav;
