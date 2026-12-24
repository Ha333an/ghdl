library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_ram_case is
end;

architecture behav of tb_ram_case is
  signal clk : std_logic := '0';
  signal op : std_logic_vector (1 downto 0) := "00";
  signal waddr, raddr : natural range 0 to 15 := 0;
  signal wdata, rdata1, rdata2, rdata3 : std_logic_vector (7 downto 0);
begin
  dut : entity work.ram_case
    port map (clk, op, waddr, wdata, raddr, rdata1, rdata2, rdata3);

  process
    procedure pulse is
    begin
      wait for 1 ns;
      clk <= '1';
      wait for 1 ns;
      clk <= '0';
    end pulse;
  begin
    --  Write.
    op <= "01";
    for i in 0 to 15 loop
      waddr <= i;
      wdata <= std_logic_vector (to_unsigned (i * 5 + 3, 8));
      pulse;
    end loop;

    --  Must not write.
    wdata <= x"ff";
    for i in 0 to 15 loop
      waddr <= i;
      op <= "00";
      pulse;
      op <= "10";
      pulse;
      op <= "11";
      pulse;
    end loop;
    op <= "00";

    --  Check.
    for i in 0 to 15 loop
      raddr <= i;
      pulse;
      assert rdata1 = std_logic_vector (to_unsigned (i * 5 + 3, 8))
        severity failure;
      assert rdata2 = std_logic_vector (to_unsigned (i * 5 + 3, 8))
        severity failure;
      assert rdata3 = std_logic_vector (to_unsigned (i * 5 + 3, 8))
        severity failure;
    end loop;
    wait;
  end process;
end;
