library ieee;
use ieee.std_logic_1164.all;

entity ram_case is
  port (
    clk : in std_logic;
    op : in std_logic_vector (1 downto 0);
    waddr : in natural range 0 to 15;
    wdata : in std_logic_vector (7 downto 0);
    raddr : in natural range 0 to 15;
    rdata1, rdata2, rdata3 : out std_logic_vector (7 downto 0));
end;

architecture behav of ram_case is
  type memory_t is array (0 to 15) of std_logic_vector (7 downto 0);
begin
  --  First choice.
  process (clk)
    variable mem1 : memory_t;
  begin
    if rising_edge (clk) then
      rdata1 <= mem1 (raddr);
      case op is
        when "01" => mem1 (waddr) := wdata;
        when others => null;
      end case;
    end if;
  end process;

  --  Not the first choice.
  process (clk)
    variable mem2 : memory_t;
  begin
    if rising_edge (clk) then
      rdata2 <= mem2 (raddr);
      case op is
        when "00" => null;
        when "01" => mem2 (waddr) := wdata;
        when "10" => null;
        when others => null;
      end case;
    end if;
  end process;

  --  Others.
  process (clk)
    variable mem3 : memory_t;
  begin
    if rising_edge (clk) then
      rdata3 <= mem3 (raddr);
      case op is
        when "00" => null;
        when "10" => null;
        when "11" => null;
        when others => mem3 (waddr) := wdata;
      end case;
    end if;
  end process;
end;
