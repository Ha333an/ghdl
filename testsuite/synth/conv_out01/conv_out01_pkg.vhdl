library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package conv_out01_pkg is
  function inv (v : std_logic_vector) return std_logic_vector;
  function pick (v : integer) return std_logic;
  function up (v : unsigned (3 downto 0)) return integer;
  function unat (v : unsigned) return integer;
end;
package body conv_out01_pkg is
  function inv (v : std_logic_vector) return std_logic_vector is
  variable r : std_logic_vector (v'length - 1 downto 0) := v; begin
    for i in r'range loop r (i) := not r (i); end loop; return r; end;
  function pick (v : integer) return std_logic is begin if v > 5 then return '1'; else return '0'; end if; end;
  function unat (v : unsigned) return integer is begin return to_integer (v); end;
  function up (v : unsigned (3 downto 0)) return integer is begin return to_integer (v) + 1; end;
end;
