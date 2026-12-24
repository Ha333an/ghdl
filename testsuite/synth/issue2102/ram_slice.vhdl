library ieee;
use ieee.std_logic_1164.all;

entity ram_slice is
  port (
    clk : in std_logic;
    we : in std_logic;
    waddr : in natural range 0 to 15;
    wbyte : in natural range 0 to 3;
    wdata : in std_logic_vector (7 downto 0);
    raddr : in natural range 0 to 15;
    rdata1, rdata2 : out std_logic_vector (31 downto 0));
end;

architecture behav of ram_slice is
  type memory_t is array (0 to 15) of std_logic_vector (31 downto 0);
begin
  --  Write a whole byte.
  process (clk)
    variable mem1 : memory_t;
  begin
    if rising_edge (clk) then
      rdata1 <= mem1 (raddr);
      if we = '1' then
        mem1 (waddr)((wbyte + 1) * 8 - 1 downto wbyte * 8) := wdata;
      end if;
    end if;
  end process;

  --  Write only a part of the byte, without enable.
  process (clk)
    variable mem2 : memory_t;
  begin
    if rising_edge (clk) then
      rdata2 <= mem2 (raddr);
      mem2 (waddr)(wbyte * 8 + 6 downto wbyte * 8 + 2) := wdata (6 downto 2);
    end if;
  end process;
end;
