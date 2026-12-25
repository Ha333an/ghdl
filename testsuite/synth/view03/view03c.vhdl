library ieee; use ieee.std_logic_1164.all; use work.pk.all;
entity sub is port (p : view mv; q : view sv; oe : std_logic); end; architecture x of sub is begin p.a <= p.b (1); p.c <= p.b (0) when oe = '1' else 'Z'; q.b <= p.c & "01"; q.c <= q.a when oe = '0' else 'Z'; end;
library ieee; use ieee.std_logic_1164.all; use work.pk.all;
entity view03 is port (s : view mv; u : view sv; oe : std_logic); end; architecture x of view03 is
 component sub is port (p : view mv; q : view sv; oe : std_logic); end component;
begin
 k : sub port map (q => u, oe => oe, p => s);
end;
