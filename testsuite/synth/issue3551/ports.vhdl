library ieee;
use ieee.std_logic_1164.all;

package ports_pkg is
  type el_t is record
    a : std_logic_vector (3 downto 0);
    v : std_logic;
  end record;
  type arr_t is array (natural range <>) of el_t;
  subtype arr2_t is arr_t (0 to 1);
  type port_t is record
    x : el_t;
    y : arr2_t;
  end record;
end;

library ieee;
use ieee.std_logic_1164.all;
use work.ports_pkg.all;

entity sub is
  generic (type t; len : natural);
  port (clk : in std_logic;
        i : in port_t;
        ti : in t;
        n : in arr_t (1 to len);
        o : out port_t;
        tq : out t;
        m : out arr2_t);
end;

architecture behav of sub is
  signal s : port_t;
  signal ts : t;
begin
  process (clk)
  begin
    if rising_edge (clk) then
      s <= i;
      o <= s;
      ts <= ti;
      tq <= ts;
      m <= i.y;
    end if;
  end process;
end;

library ieee;
use ieee.std_logic_1164.all;
use work.ports_pkg.all;

entity ports is
  port (clk : in std_logic;
        i : in port_t;
        e : out el_t;
        o : out port_t);
end;

architecture behav of ports is
  signal t : port_t;
  signal m : arr2_t;
  signal null_arr : arr_t (1 to 0);
begin
  u : entity work.sub
    generic map (t => el_t, len => 0)
    port map (clk => clk, i => i, ti => i.x, n => null_arr, o => t,
              tq => e, m => m);

  g : for k in 0 to 0 generate
    signal q : arr2_t;
  begin
    q <= m;
    o <= (t.x, q);
  end generate;
end;
