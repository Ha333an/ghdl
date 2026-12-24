library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_imem is
end tb_imem;

architecture behav of tb_imem is
  signal clk : std_ulogic;
  signal rden, wren : std_ulogic := '0';
  signal ben : std_ulogic_vector(3 downto 0);
  signal addr : std_ulogic_vector(3 downto 0);
  signal din, dout : std_ulogic_vector(31 downto 0);
begin
  dut : entity work.imem
    port map (clk_i => clk, rden_i => rden, wren_i => wren, ben_i => ben,
              addr_i => addr, data_i => din, data_o => dout);

  process
    procedure pulse is
    begin
      clk <= '0';
      wait for 1 ns;
      clk <= '1';
      wait for 1 ns;
    end pulse;

    function pattern (i : natural) return std_ulogic_vector is
    begin
      return std_ulogic_vector(to_unsigned(16#1020_4080# + i * 16#0305_0709#,
                                           32));
    end pattern;
  begin
    --  Fill the memory.
    wren <= '1';
    ben <= "1111";
    for i in 0 to 15 loop
      addr <= std_ulogic_vector(to_unsigned(i, 4));
      din <= pattern(i);
      pulse;
    end loop;

    --  Write some bytes.
    for i in 0 to 15 loop
      addr <= std_ulogic_vector(to_unsigned(i, 4));
      ben <= std_ulogic_vector(to_unsigned(i, 4));
      din <= not pattern(i);
      pulse;
    end loop;

    --  Not written.
    wren <= '0';
    ben <= "1111";
    din <= x"deadbeef";
    pulse;

    --  Check.
    rden <= '1';
    for i in 0 to 15 loop
      addr <= std_ulogic_vector(to_unsigned(i, 4));
      pulse;
      for b in 0 to 3 loop
        if to_unsigned(i, 4)(b) = '1' then
          assert dout(b * 8 + 7 downto b * 8)
            = not pattern(i)(b * 8 + 7 downto b * 8) severity failure;
        else
          assert dout(b * 8 + 7 downto b * 8)
            = pattern(i)(b * 8 + 7 downto b * 8) severity failure;
        end if;
      end loop;
    end loop;

    --  Write and read at the same time.
    wren <= '1';
    ben <= "0101";
    addr <= "0000";
    din <= x"deadbeef";
    pulse;
    assert dout = ((pattern(0) and x"ff00ff00") or
      (std_ulogic_vector'(x"deadbeef") and x"00ff00ff")) severity failure;
    wait;
  end process;
end behav;
