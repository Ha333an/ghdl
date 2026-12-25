library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--  Blocks with generics and ports.
entity block02 is
  port (clk : in std_logic;
        i : in std_logic_vector (3 downto 0);
        o, p, q, r : out std_logic_vector (3 downto 0));
end block02;

architecture behav of block02 is
  signal s : std_logic_vector (4 downto 0);
  alias s_hi : std_logic_vector (1 to 4) is s (4 downto 1);
  signal c : unsigned (3 downto 0) := x"0";
begin
  s <= i & '1';

  b1 : block
    generic (n : natural; m : natural := 3);
    generic map (n => 5);
    port (bi : in std_logic_vector (1 to 4);
          k : in unsigned (3 downto 0) := x"6";
          bo, bn : out std_logic_vector (1 to 4));
    port map (bi => s_hi, k => open, bo => o, bn => open);
  begin
    bn <= not bi;
    --  Read an output.
    bo <= bn xor std_logic_vector (k + n + m);
  end block b1;

  b2 : block
    port (bi : in std_logic_vector (3 downto 0);
          bo : out std_logic_vector (3 downto 0));
    port map (bi (3) => s (0), bi (2 downto 0) => i (3 downto 1),
              bo (0) => p (3), bo (3 downto 1) => p (2 downto 0));
  begin
    --  Nested.
    b3 : block
      port (x : in std_logic_vector (3 downto 0);
            y : out std_logic_vector (3 downto 0));
      port map (x => bi, y => bo);
      signal t : std_logic_vector (3 downto 0);
    begin
      t <= x (0) & x (3 downto 1);
      y <= t;
    end block b3;
  end block b2;

  b4 : block
    port (ck : in std_logic; cnt : inout unsigned (3 downto 0) := x"0");
    port map (ck => clk, cnt => c);
  begin
    process (ck)
    begin
      if rising_edge (ck) then
        cnt <= cnt + 3;
      end if;
    end process;
  end block b4;
  q <= std_logic_vector (c);

  g : for k in r'range generate
    b5 : block
      port (a, b : in std_logic; z : out std_logic);
      port map (a => i (k), b => s (k), z => r (k));
    begin
      z <= a xor b;
    end block b5;
  end generate g;
end behav;
