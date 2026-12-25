entity label2 is
end label2;

architecture behav of label2 is
  type rec_t is record
    dat : bit_vector (1 downto 0);
  end record;
  signal s : rec_t;
begin
  process
  begin
    s.dat <= "11";
    s:dat <= "00";
    wait;
  end process;
end behav;
