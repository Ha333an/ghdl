library ieee;
use ieee.std_logic_1164.all;

entity cnt is
  generic (max : natural := 5);
  port (clk, rst : std_logic;
        en : std_logic;
        val : out natural;
        ovf : out std_logic);
end cnt;

architecture behav of cnt is
  signal v : natural := 0;
begin
  process (clk)
  begin
    if rising_edge (clk) then
      ovf <= '0';
      if rst = '1' then
        v <= 0;
      elsif en = '1' then
        if v = max then
          v <= 0;
          ovf <= '1';
        else
          v <= v + 1;
        end if;
      end if;
    end if;
  end process;
  val <= v;
end behav;
