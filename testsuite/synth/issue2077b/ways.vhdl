library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ways is
  generic (
    width : positive := 8;
    depth : positive := 4;
    nways : positive := 3);
  port (
    clk : in std_logic;
    wen : in std_logic;
    way : in natural range 0 to nways - 1;
    waddr : in natural range 0 to depth - 1;
    din : in std_logic_vector(width - 1 downto 0);
    raddr : in natural range 0 to depth - 1;
    rway : in natural range 0 to nways - 1;
    --  Parity of each memory.
    par : out std_logic_vector(nways - 1 downto 0);
    --  The selected memory.
    dout : out std_logic_vector(width - 1 downto 0));
end entity;

architecture behav of ways is
  type memory_t is array (0 to depth - 1)
    of std_logic_vector(width - 1 downto 0);
  type memories_t is array (0 to nways - 1) of memory_t;

  function init return memories_t
  is
    variable res : memories_t;
  begin
    for i in memories_t'range loop
      for j in memory_t'range loop
        res(i)(j) := std_logic_vector(to_unsigned(i * 16 + j, width));
      end loop;
    end loop;
    return res;
  end init;

  signal memories : memories_t := init;
begin
  process (clk)
    variable p : std_logic;
  begin
    if rising_edge(clk) then
      for i in 0 to nways - 1 loop
        p := '0';
        for j in 0 to width - 1 loop
          p := p xor memories(i)(raddr)(j);
        end loop;
        par(i) <= p;
      end loop;

      if wen = '1' then
        memories(way)(waddr) <= din;
      end if;
    end if;
  end process;

  dout <= memories(rway)(raddr);
end architecture;
