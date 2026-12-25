entity xs is end; architecture a of xs is signal v : bit_vector (3 downto 0) := "0110"; signal n : integer := 5; type st is (a0, a1); constant c : string (2 to 4) := "abc"; shared variable x : bit_vector (0 to 2) := "100"; signal clk : bit; begin clk <= '1' after 1 ns, '0' after 2 ns; end;
entity extname03 is end; architecture x of extname03 is signal ev : natural := 0; begin d : entity work.xs;
 p0 : process (<<signal d.clk : bit>>) begin if rising_edge (<<signal d.clk : bit>>) then ev <= ev + 1; end if; end process;
 process variable cnt : natural := 0; begin
 assert <<signal d.v : bit_vector>>'length = 4 severity failure;
 assert <<signal d.v : bit_vector>>'left = 3 and <<signal d.v : bit_vector (0 to 3)>>'left = 0 and <<constant d.c : string>>'low = 2 severity failure;
 for i in <<constant d.c : string>>'range loop cnt := cnt * 10 + i; end loop; assert cnt = 234 severity failure;
 assert <<variable d.x : bit_vector>>'high = 2 severity failure;
 wait until <<signal d.clk : bit>>'event and <<signal d.clk : bit>> = '1'; assert now = 1 ns and <<signal d.clk : bit>>'last_value = '0' severity failure;
 wait on <<signal d.clk : bit>>'transaction; assert <<signal d.clk : bit>>'stable (5 ns) = false and <<signal d.clk : bit>>'delayed (1 ns) = '1' severity failure;
 assert <<signal d.n : integer>> = 5 severity failure; assert <<signal d.clk : bit>>'last_event = 0 ns and ev = 1 severity failure;
 report "done"; wait; end process; end;
