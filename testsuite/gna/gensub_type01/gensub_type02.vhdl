entity gensub_type02_c is generic (type t; v : integer); port (i : t; o : out integer); end;
architecture a of gensub_type02_c is
  type arr is array (natural range <>) of t;
  signal s : arr (0 to 2) ;
  signal q : t;
begin
  s <= (others => i);
  q <= i;
  o <= v when s (1) = q and s'length = 3 else -1;
end;
entity gensub_type02_sub is generic (w : natural := 5); port (o1, o2 : out integer; p : out bit_vector (1 to 3)); end;
architecture a of gensub_type02_sub is
  component gensub_type02_c is generic (type t; v : integer); port (i : t; o : out integer); end component;
  signal s : bit_vector (w downto 1) := (1 => '1', others => '0');
begin
  i1 : entity work.gensub_type02_c generic map (t => bit_vector (w downto 1), v => w) port map (s, o1);
  i2 : gensub_type02_c generic map (t => bit_vector (w downto 1), v => w + 1) port map (s, o2);
end;
entity gensub_type02 is end;
architecture a of gensub_type02 is
  signal o1, o2, o3, o4 : integer;
begin
  s1 : entity work.gensub_type02_sub port map (o1, o2, open);
  s2 : entity work.gensub_type02_sub generic map (12) port map (o3, o4, open);
  process begin
    wait for 1 ns;
    assert o1 = 5 and o2 = 6 and o3 = 12 and o4 = 13 severity failure;
    report "ok"; wait;
  end process;
end;
