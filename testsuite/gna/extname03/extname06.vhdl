use work.xnpkg.all; entity ws is end; architecture a of ws is shared variable s : pt; signal q : integer := 4; begin end;
use work.xnpkg.all; entity extname06 is end; architecture x of extname06 is procedure two (variable p : inout pt; signal q : in integer) is begin p.inc (q); assert p.get = 4 severity failure; report "done"; end;
begin d : entity work.ws; two (<<variable d.s : pt>>, <<signal d.q : integer>>); end;
