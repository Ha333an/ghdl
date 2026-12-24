library ieee;
use ieee.std_logic_1164.all;

--  FFs whose assignments are not a simple clocked if statement.
entity dff_tree is
  port (clk, rst, rst2, en : in std_logic;
        inp : in std_logic_vector (7 downto 0);
        o1 : out std_logic_vector (7 downto 0);
        o2 : out std_logic_vector (3 downto 0);
        o3 : out std_logic_vector (7 downto 0);
        o4 : out std_logic);
end;

architecture behav of dff_tree is
  type rec_t is record
    a : std_logic_vector (1 downto 0);
    b : std_logic_vector (1 downto 0);
    c : std_logic_vector (2 downto 0);
    d : std_logic;
  end record;

  constant rec_init : rec_t := ("00", "00", "000", '0');

  signal r1, r3 : rec_t := rec_init;
  signal r2 : std_logic_vector (3 downto 0) := x"0";
  signal r4 : std_logic := '0';
begin
  --  Only one element is reset, elements are assigned together.
  p1 : process (clk, rst)
  begin
    if rst = '1' then
      r1.b <= "10";
    elsif rising_edge (clk) then
      if en = '1' then
        r1.a <= inp (1 downto 0);
        r1.b <= r1.a;
        r1.c <= inp (4 downto 2);
      end if;
      r1.d <= inp (7);
    end if;
  end process;
  o1 <= r1.a & r1.b & r1.c & r1.d;

  --  The clock edge is in both branches.
  p2 : process (clk)
  begin
    if rst = '1' then
      if rising_edge (clk) then
        r2 <= x"3";
      end if;
    else
      if rising_edge (clk) and en = '1' then
        r2 <= inp (3 downto 0);
      end if;
    end if;
  end process;
  o2 <= r2;

  --  Two asynchronous resets, the second one is partial.
  p3 : process (clk, rst, rst2)
  begin
    if rst = '1' then
      r3 <= ("01", "10", "101", '1');
    elsif rst2 = '1' then
      r3.b <= "11";
      r3.d <= '0';
    elsif rising_edge (clk) then
      if en = '1' then
        r3.a <= inp (1 downto 0);
        r3.b <= inp (3 downto 2);
      end if;
      r3.c <= inp (6 downto 4);
      r3.d <= not r3.d;
    end if;
  end process;
  o3 <= r3.a & r3.b & r3.c & r3.d;

  --  Several conditions for the same edge.
  r4 <= '0' when rst = '1' else
        '1' when inp (0) = '1' and rising_edge (clk) else
        '0' when inp (1) = '1' and rising_edge (clk);
  o4 <= r4;
end;
