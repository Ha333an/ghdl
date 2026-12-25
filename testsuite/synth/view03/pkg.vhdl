library ieee; use ieee.std_logic_1164.all;
package pk is type rt is record a : std_logic; b : std_logic_vector (2 downto 0); c : std_logic; end record;
 view mv of rt is a : out; b : in; c : inout; end view; type rta is array (0 to 1) of rt; alias sv is mv'converse; end;
