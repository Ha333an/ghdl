library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity conv_out01_c is port (i : std_logic_vector (3 downto 0); a : out std_logic_vector (3 downto 0); b : out integer range 0 to 15;
  c, d : out unsigned (3 downto 0); e : out std_logic; f : out std_logic_vector (7 downto 0)); end;
architecture a of conv_out01_c is begin
  a <= i; b <= to_integer (unsigned (i)); c <= unsigned (i); d <= unsigned (i) + 1; e <= i (0); f <= i & i;
end;
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.conv_out01_pkg.all;
entity conv_out01 is port (i : std_logic_vector (3 downto 0); a : out std_logic_vector (3 downto 0); b : out std_logic;
  c : out integer; d : out integer; e : out std_logic; f : out std_logic_vector (7 downto 0);
  g, h : out std_logic_vector (3 downto 0); k : out integer; l : out std_logic_vector (3 downto 0)); end;
architecture a of conv_out01 is
  component conv_out01_c is port (i : std_logic_vector (3 downto 0); a : out std_logic_vector (3 downto 0); b : out integer range 0 to 15;
  c, d : out unsigned (3 downto 0); e : out std_logic; f : out std_logic_vector (7 downto 0)); end component;
begin
  u : entity work.conv_out01_c port map (i, inv (a) => a, pick (b) => b, up (c) => c, unat (d) => d, to_x01 (e) => e,
    inv (f (7 downto 4)) => f (3 downto 0), std_logic_vector (f (3 downto 0)) => f (7 downto 4));
  u2 : conv_out01_c port map (i => i, a => g);
  process (i)
    variable n : integer; variable s : std_logic_vector (3 downto 0); 
    procedure q (v : std_logic_vector (3 downto 0); x : out unsigned (3 downto 0)) is begin x := unsigned (v) xor "0011"; end;
  begin
    q (i, up (x) => n); k <= n;
    q (v => i, std_logic_vector (x) => s); l <= s;
  end process;
  h <= i;
end;
