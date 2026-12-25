library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package gengen01_gc_p is
  subtype u8 is unsigned (7 downto 0);
  function op1 (l, r : u8) return u8;
end;
package body gengen01_gc_p is function op1 (l, r : u8) return u8 is begin return l + r; end; end;
use work.gengen01_gc_p.all; library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity gengen01_gc is end;
architecture a of gengen01_gc is
  signal i, j, o : u8 := x"03";
  function g generic (type t; k : t; function op (l, r : t) return t; m : natural) parameter (a, b : t) return t is
    variable r : t := a;
  begin
    for i in 1 to m loop r := op (op (r, b), k); end loop; return r;
  end;
  function f is new g generic map (u8, x"05", op1, 1);
begin
  process (all) begin o <= f (i, j); end process;
  process begin wait for 1 ns; assert o = 11 severity failure; report "ok"; wait; end process;
end;
