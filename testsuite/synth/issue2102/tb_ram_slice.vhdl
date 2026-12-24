library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_ram_slice is
end;

architecture behav of tb_ram_slice is
  signal clk : std_logic := '0';
  signal we : std_logic := '0';
  signal waddr, raddr : natural range 0 to 15 := 0;
  signal wbyte : natural range 0 to 3 := 0;
  signal wdata : std_logic_vector (7 downto 0);
  signal rdata1, rdata2 : std_logic_vector (31 downto 0);

  function value (a, b : natural) return std_logic_vector is
  begin
    return std_logic_vector (to_unsigned ((a * 37 + b * 91 + 5) mod 256, 8));
  end value;
begin
  dut : entity work.ram_slice
    port map (clk, we, waddr, wbyte, wdata, raddr, rdata1, rdata2);

  process
    procedure pulse is
    begin
      wait for 1 ns;
      clk <= '1';
      wait for 1 ns;
      clk <= '0';
    end pulse;
  begin
    --  Write, not in order.
    we <= '1';
    for b in 3 downto 0 loop
      for a in 0 to 15 loop
        waddr <= a;
        wbyte <= b;
        wdata <= value (a, b);
        pulse;
      end loop;
    end loop;

    --  Not enabled (but the second memory is written with the same value).
    we <= '0';
    waddr <= 3;
    wbyte <= 2;
    wdata <= value (3, 2) xor x"83";
    pulse;

    for a in 0 to 15 loop
      raddr <= a;
      pulse;
      for b in 0 to 3 loop
        assert rdata1 (b * 8 + 7 downto b * 8) = value (a, b)
          severity failure;
        assert rdata2 (b * 8 + 6 downto b * 8 + 2)
          = value (a, b)(6 downto 2) severity failure;
      end loop;
    end loop;
    report "done";
    wait;
  end process;
end;
