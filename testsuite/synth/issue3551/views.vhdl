library ieee;
use ieee.std_logic_1164.all;

package views_pkg is
  type bus_t is record
    req : std_logic_vector (3 downto 0);
    ack : std_logic;
  end record;
  view bus_view of bus_t is
    req : out;
    ack : in;
  end view;
  type el_t is record
    a : std_logic_vector (3 downto 0);
    v : std_logic;
  end record;
  type arr_t is array (0 to 1) of el_t;
end;

library ieee;
use ieee.std_logic_1164.all;
use work.views_pkg.all;

entity views is
  port (clk : in std_logic;
        b : view bus_view;
        i : in arr_t;
        o : out arr_t);
end;

architecture behav of views is
begin
  process (clk)
  begin
    if rising_edge (clk) then
      if b.ack = '1' then
        b.req <= i (0).a;
        o <= i;
      end if;
    end if;
  end process;
end;
