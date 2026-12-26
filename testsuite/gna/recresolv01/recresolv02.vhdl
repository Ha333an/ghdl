library ieee;
use ieee.std_logic_1164.all;

--  Elements that are constrained by a generic.
entity recresolv02_sub is
  generic (n : natural);
end;

architecture behav of recresolv02_sub is
  type bus_t is record
    d : std_ulogic_vector (n downto 0);
    u, w : std_ulogic_vector;
    en : std_ulogic;
  end record;
  subtype res_bus_t is (d (resolved), u (resolved), en resolved) bus_t;
  subtype res_bus2_t is res_bus_t (u (n downto 0), w (1 to 2));
  type bus_arr_t is array (natural range <>) of res_bus_t;

  signal s : res_bus2_t;
  signal t : bus_arr_t (0 to 1) (u (0 to n), w (1 to n));
begin
  s.d <= (others => 'Z');
  s.d <= (0 => '1', others => 'Z');
  s.u <= (others => 'L');
  s.u <= (0 => '1', others => 'Z');
  s.en <= 'L';
  s.en <= '1';
  s.w <= "10";

  t (1).u <= (others => '1');
  t (1).u <= (0 => '0', others => 'Z');
  t (0).d <= s.d;
  t (0).d <= (others => 'H');

  process
  begin
    wait for 1 ns;
    assert s.d (0) = '1' and s.d (n) = 'Z' severity failure;
    assert s.u (0) = '1' and s.u (n) = 'L' severity failure;
    assert s.en = '1' and s.w = "10" severity failure;
    assert t (1).u (0) = 'X' and t (1).u (n) = '1' severity failure;
    assert t (0).d (0) = '1' and t (0).d (n) = 'H' severity failure;
    assert t (0).d'length = n + 1 and t (0).w'length = n severity failure;
    report "done";
    wait;
  end process;
end behav;

entity recresolv02 is
end;

architecture behav of recresolv02 is
begin
  dut1 : entity work.recresolv02_sub generic map (1);
  dut3 : entity work.recresolv02_sub generic map (3);
end behav;
