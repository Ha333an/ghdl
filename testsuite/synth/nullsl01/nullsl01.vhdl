library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity nullsl01 is generic (w : natural := 0; m : natural := 0);
  port (clk : std_logic; k : unsigned (1 downto 0); d : std_logic_vector (7 downto 0); q, r, s, t, v : out std_logic_vector (7 downto 0)); end;
architecture a of nullsl01 is
  type mem_t is array (0 to 3) of std_logic_vector (7 downto 0);
  type mem1_t is array (0 to 3) of std_logic_vector (7 downto 7);
  type one_t is array (3 to 3) of std_logic_vector (7 downto 0);
  signal mem : mem_t := (others => x"00"); signal mem1 : mem1_t := (others => "0");
  signal one : one_t := (others => x"00");
  signal o1 : std_logic_vector (5 downto 5) := "0";
begin
  -- null dynamic slice as a value
  q <= d (to_integer (k) + w - 1 downto to_integer (k)) & d;
  process (clk) 
    variable x : std_logic_vector (7 downto 0) := x"00";
  begin
    if rising_edge (clk) then
      mem (to_integer (k)) <= d;
      mem (to_integer (k)) (m + 6 downto 7) <= d (m + 6 downto 7);
      mem1 (to_integer (k)) <= d (0 downto 0);
      x (to_integer (k) + w - 1 downto to_integer (k)) := d (w - 1 downto 0);
      x := x xor d; r <= x;
    end if;
  end process;
  s <= mem (to_integer (k));
  t <= "0000000" & mem1 (to_integer (k));
  v <= mem (to_integer (k)) (6 downto 7) & mem (to_integer (k));
end;
