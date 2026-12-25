entity err08 is
  port (sel : bit_vector (1 downto 0); o1 : out bit_vector (1 downto 0);
        o2 : out bit);
end;

architecture behav of err08 is
  procedure inc (signal res : out bit_vector (2 downto 0)) is
  begin
    for i in res'range loop
      res (i) <= sel (i);
    end loop;
  end inc;
begin
  inc (res (1 downto 0) => o1, res (2) => o2);
end;
