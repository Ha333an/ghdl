entity ys is end; architecture a of ys is type r is record a, b : integer; end record; shared variable x, y : integer := 3; shared variable v : bit_vector (0 to 3) := "0011"; shared variable z : string (1 to 3) := "abc"; signal s, s2 : bit; signal i : integer := 3; begin end;
entity extname04 is end; architecture x of extname04 is
 procedure p (variable a : inout integer; signal b : in bit; signal c : out bit) is begin a := a + 1; c <= not b; end; function f (signal s : bit) return bit is begin return s'last_value; end;
begin d : entity work.ys; process variable l : integer; variable w : string (1 to 3); variable bv : bit_vector (0 to 3); begin
 <<variable d.x : integer>> := 7;
 <<variable d.v : bit_vector (0 to 3)>> := <<variable d.v : bit_vector (0 to 3)>> (1 to 3) & '1'; assert <<variable d.v : bit_vector (0 to 3)>> = "0111" severity failure;
 <<variable d.v : bit_vector (0 to 3)>> (1 to 3) := <<variable d.v : bit_vector (0 to 3)>> (0 to 2); assert <<variable d.v : bit_vector>> = "0011" severity failure;
 p (<<variable d.x : integer>>, <<signal d.s : bit>>, <<signal d.s2 : bit>>); wait for 1 ns; assert <<variable d.x : integer>> = 8 and <<signal d.s2 : bit>> = '1' and f (<<signal d.s2 : bit>>) = '0' severity failure;
 for i in <<variable d.z : string>>'reverse_range loop w (4 - i) := <<variable d.z : string>> (i); end loop; assert w = "cba" severity failure;
 case <<signal d.i : integer>> is when 3 => null; when others => assert false severity failure; end case; assert <<variable d.z : string>> (<<signal d.i : integer>>) = 'c' severity failure;
 report "done"; wait; end process; end;
