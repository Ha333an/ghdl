library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gensub01_sub is
  port (i : unsigned (7 downto 0); o : out unsigned (7 downto 0));
end;
architecture behav of gensub01_sub is
begin
  o <= i + 1;
end;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gensub01 is
  port (clk : std_logic;
        a, b : unsigned (7 downto 0);
        x, y, z, w : out unsigned (7 downto 0));
end;

architecture behav of gensub01 is
  function add generic (n : natural)
    parameter (v : unsigned (7 downto 0)) return unsigned is
  begin
    return v + n;
  end;
  function inv generic (type t; function "not" (v : t) return t)
    parameter (v : t) return t is
  begin
    return not v;
  end;
  function zero generic (n : natural) return natural is
  begin
    return n;
  end;
  procedure acc generic (n : natural)
    parameter (signal r : inout unsigned (7 downto 0);
               v : unsigned (7 downto 0)) is
  begin
    r <= r + v + n;
  end;
  function add3 is new add generic map (3);
  function inv8 is new inv
    generic map (t => unsigned (7 downto 0), "not" => "not");
  function z5 is new zero generic map (5);
  procedure acc2 is new acc generic map (2);
  function both (v : unsigned (7 downto 0)) return unsigned is
  begin
    return inv8 (add3 (v));
  end;
  signal r : unsigned (7 downto 0) := x"00";
begin
  x <= both (a);
  y <= b + z5;
  w <= r;
  process (clk)
  begin
    if rising_edge (clk) then
      acc2 (r, a);
    end if;
  end process;
  inst : entity work.gensub01_sub port map (i => add3 (b), add3 (o) => z);
end;
