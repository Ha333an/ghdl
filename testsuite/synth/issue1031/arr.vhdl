entity arr is
  port (a, b : bit_vector (7 downto 0);
        o : out bit_vector (31 downto 0));
end arr;

architecture behav of arr is
  type vec_arr is array (natural range <>) of bit_vector (7 downto 0);
  type rec is record
    v : vec_arr (3 downto 0);
    e : bit;
  end record;

  signal s1 : vec_arr (0 to 3);
  signal s2 : vec_arr (0 to 3);
  signal s3 : rec;
begin
  --  One element.
  s1 <= (others => a);
  s1 (0) <= b;

  --  A part of an element.
  s2 <= (others => a);
  s2 (2)(4 downto 1) <= b (3 downto 0);

  --  Several elements of a record element.
  s3 <= (v => (others => a), e => '0');
  s3.v (2 downto 1) <= (a, b);

  o <= s1 (0) & s2 (1) & s3.v (2) & s1 (3);
end behav;
