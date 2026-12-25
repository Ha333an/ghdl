library ieee; use ieee.std_logic_1164.all;
entity pmux02 is
  port (clk : std_logic; s : std_logic_vector (2 downto 0); a, b, c, d, e : std_logic_vector (3 downto 0);
        o, q : out std_logic_vector (3 downto 0));
end;
architecture behav of pmux02 is
  signal t : std_logic_vector (3 downto 0);
  --  Not driven.
  signal u0, u1, u2, u3 : std_logic_vector (3 downto 0) := "1010";
  signal r : std_logic_vector (3 downto 0) := "0000";
begin
  --  The first alternatives are not driven.
  t <= a xor b;
  process (all) begin
    case s is
      when "000" => o <= a;
      when "001" => o <= b;
      when "010" => o <= u0;
      when "011" => o <= u1;
      when "100" => o <= u2;
      when "101" => o <= t;
      when others => o <= r;
    end case;
  end process;
  process (clk) begin
    if rising_edge (clk) then
      case s is
        when "000" => r <= a;
        when "001" => r <= b;
        when "010" => r <= t;
        when "011" => r <= not r;
        when "100" => r <= e;
        when others => null;
      end case;
    end if;
  end process;
  q <= r;
end;
