library ieee; use ieee.std_logic_1164.all; use work.pk.all;
entity tb_view03 is end; architecture x of tb_view03 is signal s, u : rt; signal oe : std_logic; 
begin d : entity work.view03 port map (s, u, oe);
 process begin
  for i in 0 to 63 loop
   oe <= '1' when i mod 2 = 1 else '0'; s.b <= (std_logic'val (2 + i / 2 mod 2), std_logic'val (2 + i / 4 mod 2), std_logic'val (2 + i / 8 mod 2)); u.a <= std_logic'val (2 + i / 16 mod 2);
   s.c <= 'Z'; u.c <= 'Z'; if i mod 2 = 0 then s.c <= std_logic'val (2 + i / 32); end if;
   wait for 1 ns;
   assert s.a = s.b (1) severity failure;
   if oe = '1' then
     assert s.c = s.b (0) and u.c = 'Z' severity failure;
   else
     assert s.c = std_logic'val (2 + i / 32) and u.c = u.a severity failure;
   end if;
   assert u.b = s.c & "01" severity failure;
  end loop; wait; end process; end;
