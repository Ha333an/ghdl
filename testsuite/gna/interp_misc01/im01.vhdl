entity im01 is end;
architecture behav of im01 is
  signal sel0, sel1, y : bit;
  signal i : bit;
  signal o : bit_vector (3 downto 0);
  alias al : bit_vector (1 downto 0) is o (2 downto 1);
  signal cnt : natural := 0;
  signal acnt, acnt1 : natural := 0;

  procedure proc (signal c : inout natural;
                  signal inp : bit_vector (3 downto 0)) is
  begin
    if inp'event then
      c <= c + 1;
    end if;
  end proc;
begin
  --  Selector whose subtype is anonymous.
  with bit_vector'(sel0, sel1) select
    y <= '0' when "00", '1' when "01", '1' when "10", '0' when "11";

  --  Loop without statements.
  process (i)
  begin
    for x in 0 to 7 loop
    end loop;
    o <= (others => i);
  end process;

  --  Attribute of an individually associated signal.
  proc (cnt, inp (3 downto 0) => o);

  --  Attribute of an alias.
  process (o)
  begin
    if al'event then
      acnt <= acnt + 1;
    end if;
    if al (1)'event then
      acnt1 <= acnt1 + 1;
    end if;
  end process;

  process
  begin
    wait for 1 ns;
    assert y = '0' severity failure;
    sel1 <= '1'; i <= '1';
    wait for 1 ns;
    assert y = '1' and o = "1111" severity failure;
    sel0 <= '1'; i <= '0';
    wait for 1 ns;
    assert y = '0' and o = "0000" severity failure;
    assert cnt = 2 and acnt = 2 and acnt1 = 2 severity failure;
    wait;
  end process;
end;
