library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package wave_pkg is
  procedure wave_start;
  attribute foreign of wave_start : procedure is "VHPIDIRECT ghdl_wave_start";
  procedure wave_stop;
  attribute foreign of wave_stop : procedure is "VHPIDIRECT ghdl_wave_stop";
end wave_pkg;

package body wave_pkg is
  procedure wave_start is
  begin
    assert false report "VHPI" severity failure;
  end wave_start;

  procedure wave_stop is
  begin
    assert false report "VHPI" severity failure;
  end wave_stop;
end wave_pkg;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.wave_pkg.all;

entity wctrl is
  generic (init_stop : boolean := false);
end wctrl;

architecture behav of wctrl is
  type t_state is (idle, run);
  signal cnt : unsigned (7 downto 0) := x"00";
  signal int : integer := 0;
  signal bv : bit_vector (3 downto 0) := x"0";
  signal r : real := 0.0;
  signal st : t_state := idle;
  signal b : boolean := false;
  --  Changes only while the dump is suspended.
  signal once : std_logic := '0';
begin
  --  An event every ns.
  process
  begin
    for i in 1 to 50 loop
      wait for 1 ns;
      cnt <= cnt + 1;
      int <= i;
      bv <= not bv;
      r <= real (i);
      st <= t_state'val (i mod 2);
      b <= not b;
      if i = 15 then
        once <= '1';
      end if;
    end loop;
    wait;
  end process;

  process
  begin
    if init_stop then
      wave_stop;
    end if;
    wait for 10 ns;
    wave_stop;
    wait for 10 ns;
    wave_start;
    wait for 5 ns;
    --  No effect: the last call of the time step wins.
    wave_stop;
    wait for 0 ns;
    wave_start;
    wait for 5 ns;
    wave_stop;
    wait for 10 ns;
    wave_start;
    wait;
  end process;
end behav;
