library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity imem is
  generic (
    awidth : natural := 4);
  port (
    clk_i  : in  std_ulogic;
    rden_i : in  std_ulogic;
    wren_i : in  std_ulogic;
    ben_i  : in  std_ulogic_vector(3 downto 0);
    addr_i : in  std_ulogic_vector(awidth - 1 downto 0);
    data_i : in  std_ulogic_vector(31 downto 0);
    data_o : out std_ulogic_vector(31 downto 0));
end entity;

architecture arrayofarrays of imem is
  type imem_file8_t is array (0 to 2**awidth - 1)
    of std_ulogic_vector(7 downto 0);
  type imem_ram_t is array (0 to 3) of imem_file8_t;
begin
  process (clk_i)
    variable memory : imem_ram_t;
  begin
    if rising_edge(clk_i) then
      if wren_i = '1' then
        for x in memory'range loop
          if ben_i(x) = '1' then
            memory(x)(to_integer(unsigned(addr_i))) :=
              data_i((x+1)*8-1 downto x*8);
          end if;
        end loop;
      end if;
      if rden_i = '1' then
        for x in memory'range loop
          data_o((x+1)*8-1 downto x*8) <=
            memory(x)(to_integer(unsigned(addr_i)));
        end loop;
      end if;
    end if;
  end process;
end architecture;
