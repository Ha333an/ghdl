library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_indassoc01 is
end;

architecture behav of tb_indassoc01 is
  signal clk, rst, c1, r6 : std_logic;
  signal a, b, r1, q1, q2, r4, r5 : std_logic_vector (3 downto 0);
  signal sel : std_logic_vector (1 downto 0);
  signal q3 : std_logic_vector (7 downto 0);
begin
  dut : entity work.indassoc01
    port map (clk, rst, a, b, sel, r1, c1, q1, q2, q3, r4, r5, r6);

  process
    variable h, l, cnt, p, q, z : std_logic_vector (3 downto 0);
    variable tog : std_logic;
    variable s : unsigned (4 downto 0);
    variable hl, x : std_logic_vector (7 downto 0);
  begin
    clk <= '0';
    rst <= '1';
    a <= "0000";
    b <= "0000";
    sel <= "00";
    wait for 1 ns;
    clk <= '1';
    wait for 1 ns;
    rst <= '0';
    hl := x"00";
    cnt := "0000";
    tog := '0';
    for i in 0 to 1023 loop
      clk <= '0';
      a <= std_logic_vector (to_unsigned ((i / 4) mod 16, 4));
      b <= std_logic_vector (to_unsigned ((i / 64) mod 16, 4));
      sel <= std_logic_vector (to_unsigned ((i + i / 16) mod 4, 2));
      wait for 1 ns;

      s := unsigned ('0' & a) + 1;
      assert c1 & r1 = std_logic_vector (s) severity failure;

      x := a & b;
      if sel (1) = '1' then
        x := b & a;
      end if;
      assert r4 = (x (7 downto 4) xor x (5 downto 2)) severity failure;
      assert r5 = x (3 downto 0) severity failure;
      assert r6 = (x (7) xor x (0)) severity failure;

      hl (3 downto 0) := b;
      case sel is
        when "00" => hl (3 downto 0) := a;
        when "01" => hl (6 downto 3) := a;
        when "10" => null;
        when others => hl := a & not a;
      end case;
      if sel (0) = '1' then
        cnt := std_logic_vector (unsigned (cnt) + unsigned (a));
        tog := not tog;
      end if;
      clk <= '1';
      wait for 1 ns;
      assert q1 & q2 = hl severity failure;
      assert q3 = "000" & tog & cnt severity failure;
    end loop;
    report "indassoc01 ok";
    wait;
  end process;
end;
