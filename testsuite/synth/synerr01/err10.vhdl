library ieee;
use ieee.std_logic_1164.all;

entity err10_sub is
  port (data : inout std_logic_vector (1 downto 0));
end entity;

architecture behav of err10_sub is
begin
  data <= "10";
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity err10 is
  port (io : inout std_logic_vector (1 downto 1));
end entity;

architecture behav of err10 is
begin
  u : entity work.err10_sub
    port map (data (0) => io (0),
              data (1) => io (1));
end architecture;
