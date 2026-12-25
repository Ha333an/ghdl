entity gengen01_gt1_e is generic (type t; function op (l, r : t) return t; function op2 (l, r : t) return t is op); port (i, j : t; o : out t); end;
architecture a of gengen01_gt1_e is begin o <= op2 (i, j); end;
entity gengen01_gt1 is end;
architecture a of gengen01_gt1 is
  function op1 (l, r : integer) return integer is begin return l + r; end;
  component gengen01_gt1_e is generic (type t; function op (l, r : t) return t; function op2 (l, r : t) return t is op); port (i, j : t; o : out t); end component;
  signal i, o, o1 : integer := 4; 
begin
  u0 : entity work.gengen01_gt1_e generic map (integer, op1) port map (i, i, o);
  u1 : gengen01_gt1_e generic map (integer, op1) port map (i, i, o1);
  process begin wait for 1 ns; assert o = 8 and o1 = 8 severity failure; report "ok"; wait; end process;
end;
