library ieee;
use ieee.std_logic_1164.all;

entity lay is
  port (clk : in std_logic;
        i : in std_logic_vector (3 downto 0);
        w : in natural range 0 to 3;
        o : out std_logic_vector (3 downto 0));
end;

architecture behav of lay is
  type st_t is (idle, run, done);
  type el_t is record
    a : std_logic_vector (3 downto 0);
    \B;=1\ : std_logic;
  end record;
  type arr_t is array (natural range <>) of el_t;
  type mat_t is array (0 to 1, 3 downto 2) of st_t;
  type rec_t is record
    st : st_t;
    n : natural range 0 to 9;
    els : arr_t (2 to 4);
    m : mat_t;
  end record;
  type mem_t is array (0 to 3) of std_logic_vector (3 downto 0);
  signal r : rec_t :=
    (idle, 5, (others => (x"a", '0')), (others => (others => run)));
  signal mem : mem_t := (x"1", x"2", x"3", x"4");
begin
  p: process (clk)
    variable v : el_t := (x"0", '0');
  begin
    if rising_edge (clk) then
      v.a := i xor v.a;
      v.\B;=1\ := not v.\B;=1\;
      r.els (3) <= v;
      r.els (4) <= r.els (3);
      r.m (1, 2) <= done;
      r.st <= run;
      r.n <= w;
      mem (w) <= i;
    end if;
  end process;
  o <= r.els (4).a xor mem (w);
end;
