library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_ways is
end tb_ways;

architecture behav of tb_ways is
  signal clk : std_logic;
  signal wen : std_logic := '0';
  signal way, rway : natural range 0 to 2 := 0;
  signal waddr, raddr : natural range 0 to 3 := 0;
  signal din, dout : std_logic_vector(7 downto 0);
  signal par : std_logic_vector(2 downto 0);
begin
  dut : entity work.ways
    port map (clk => clk, wen => wen, way => way, waddr => waddr, din => din,
              raddr => raddr, rway => rway, par => par, dout => dout);

  process
    procedure pulse is
    begin
      clk <= '0';
      wait for 1 ns;
      clk <= '1';
      wait for 1 ns;
    end pulse;

    type model_t is array (0 to 2, 0 to 3) of natural;
    variable model : model_t;

    procedure check
    is
      variable v : std_logic_vector(7 downto 0);
    begin
      for j in 0 to 3 loop
        raddr <= j;
        pulse;
        for i in 0 to 2 loop
          rway <= i;
          wait for 1 ns;
          v := std_logic_vector(to_unsigned(model(i, j), 8));
          assert dout = v severity failure;
          assert par(i) = (v(7) xor v(6) xor v(5) xor v(4)
                             xor v(3) xor v(2) xor v(1) xor v(0))
            severity failure;
        end loop;
      end loop;
    end check;
  begin
    --  Initial values.
    for i in 0 to 2 loop
      for j in 0 to 3 loop
        model(i, j) := i * 16 + j;
      end loop;
    end loop;
    check;

    for i in 0 to 2 loop
      for j in 0 to 3 loop
        way <= i;
        waddr <= j;
        model(i, j) := (i * 37 + j * 91 + 13) mod 256;
        din <= std_logic_vector(to_unsigned(model(i, j), 8));
        wen <= '1';
        pulse;
        wen <= '0';
        check;
      end loop;
    end loop;
    wait;
  end process;
end behav;
