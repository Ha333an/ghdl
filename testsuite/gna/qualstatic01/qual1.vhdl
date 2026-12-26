library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity qual1_comp is
  generic (n : natural);
  port (a : in std_logic_vector (1 downto 0));
end;

architecture behav of qual1_comp is
begin
  --  The value is available without a delta cycle (no implicit signal).
  assert to_integer (unsigned (a)) = n severity failure;
end behav;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--  A qualified expression with an unconstrained type mark is globally static.
entity qual1 is
  generic (g : std_logic_vector (1 downto 0) := "10");
end;

architecture behav of qual1 is
  signal s : bit_vector (0 to 4);
begin
  u1 : entity work.qual1_comp
    generic map (2) port map (std_logic_vector'("10"));
  u2 : entity work.qual1_comp
    generic map (to_integer (unsigned'("10")))
    port map (std_logic_vector (unsigned'(unsigned (g))));

  g1 : case to_integer (unsigned'("10")) generate
    when 2 =>
      s (0) <= '1';
    when others =>
  end generate;
  g2 : case unsigned'(unsigned (g)) generate
    when "10" =>
      s (1) <= '1';
    when others =>
  end generate;
  g3 : for i in 2 to to_integer (unsigned'("11")) generate
    s (i) <= '1';
  end generate;
  g4 : if to_integer (unsigned (std_logic_vector'("10"))) = 2 generate
    s (4) <= '1';
  end generate;

  process
  begin
    wait for 1 ns;
    assert s = "11111" severity failure;
    wait;
  end process;
end behav;
