--  The properties of the arbiter are also checked by simulation.
library ieee;
use ieee.std_logic_1164.all;

entity tb_arbiter is
  generic (broken : boolean := false);
end tb_arbiter;

architecture behav of tb_arbiter is
  signal clk : std_logic := '0';
  signal req, grant : std_logic_vector (2 downto 0) := "000";
begin
  dut : entity work.arbiter
    generic map (broken => broken)
    port map (clk => clk, req => req, grant => grant);

  process
    type req_array is array (natural range <>) of std_logic_vector (2 downto 0);
    constant reqs : req_array :=
      ("001", "111", "111", "111", "111", "010", "000", "101", "101", "101");
  begin
    for i in reqs'range loop
      req <= reqs (i);
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;
      clk <= '0';
    end loop;
    wait;
  end process;
end behav;
