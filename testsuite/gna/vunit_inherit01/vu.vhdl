library ieee; use ieee.std_logic_1164.all;
entity vu is end;
architecture a of vu is signal clk, a, b : std_logic := '0'; begin
  process begin for i in 0 to 9 loop clk <= '0'; wait for 5 ns; clk <= '1'; wait for 5 ns; end loop; wait; end process;
  a <= '1' after 22 ns, '0' after 48 ns;
end;
vunit issue_1899_vu0 {
  
  -- Using named sequences
  sequence s_a (boolean a) is {a; a};
  sequence s_b (boolean b) is {b};

}

vunit issue_1899_vu1 (vu(a)) {

  inherit issue_1899_vu0;

  -- All is sensitive to rising edge of clk
  default clock is rising_edge(clk);

  SERE_0_a : assert always s_a(a) |-> s_b(b);

}
