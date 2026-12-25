entity incbind01_sub is generic (a, b, c : natural := 9); port (p, q : in natural := 3; o : out natural); end;
architecture x of incbind01_sub is begin
 process begin wait for 1 ns; if a = 1 then assert b = 4 and c = 3 severity failure; else assert a = 7 and b = 6 and c = 7 severity failure; end if; assert p = 4 and q = 5 severity failure; wait; end process; o <= p; end;
entity incbind01 is end;
architecture x of incbind01 is
 component comp is generic (u, v : natural := 7); port (i, j : in natural; k : out natural); end component;
 for c1 : comp use entity work.incbind01_sub generic map (b => 2, a => 1) port map (o => k, q => j, p => i);
 for c2 : comp use entity work.incbind01_sub generic map (c => v, a => u) port map (o => k, q => j, p => i);
 signal s1, s2 : natural;
begin
 c1 : comp port map (4, 5, s1);
 c2 : comp port map (4, 5, s2);
end;
configuration incbind01_cfg of incbind01 is for x
 for c1 : comp generic map (c => 3, b => 4); end for;
 for c2 : comp generic map (b => 6); end for;
end for; end;
