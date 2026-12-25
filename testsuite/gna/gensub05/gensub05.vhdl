package gensub05p is
  function f generic (k : natural) parameter (a : natural) return natural;
  function f generic (k : natural) parameter (a : boolean) return natural;
  function g is new f [natural return natural] generic map (3);
  procedure p generic (type t; function image (v : t) return string) parameter (n : natural);
  procedure p generic (type t; function image (v : t) return string) parameter (n : bit; v : t);
end;
package body gensub05p is
  function f generic (k : natural) parameter (a : natural) return natural is begin return a + k; end;
  function f generic (k : natural) parameter (a : boolean) return natural is begin if a then return k; else return 0; end if; end;
  procedure p generic (type t; function image (v : t) return string) parameter (n : natural) is begin report "natural " & natural'image (n); end;
  procedure p generic (type t; function image (v : t) return string) parameter (n : bit; v : t) is begin report image (v); end;
end;
use work.gensub05p.all;
entity gensub05 is end;
architecture x of gensub05 is
  function h is new f [boolean return natural] generic map (k => 7);
  function h is new work.gensub05p.f [natural return natural] generic map (k => 7);
  function im (v : integer) return string is begin return "<" & integer'image (v) & ">"; end;
  procedure q is new p [natural] generic map (t => integer, image => im);
begin
 process  function l generic (k : natural) parameter (a : natural) return natural is begin return a + k; end;
  function l generic (k : natural) parameter (a : boolean) return natural is begin if a then return k; else return 0; end if; end;
  function m is new l [natural return natural] generic map (10);
  function m is new l [boolean return natural] generic map (20);
 begin
  assert m (1) = 11 and m (true) = 20 severity failure;
  report integer'image (g (1)) & " " & integer'image (h (true)) & " " & integer'image (h (5)); q (4);
  assert g (1) = 4 and h (true) = 7 and h (5) = 12 severity failure;
  wait; end process;
end;
