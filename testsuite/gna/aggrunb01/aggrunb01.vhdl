entity aggrunb01 is end;
architecture behav of aggrunb01 is
  type t_slv_array is array (natural range <>) of bit_vector;
  type t_data is record
    val_1 : t_slv_array (0 to 1)(7 downto 0);
    val_2 : t_slv_array (0 to 0);
  end record;
  constant c : t_data := (others => (others => x"FE"));
begin
  assert c.val_1 (1) = x"fe" and c.val_2 (0) = x"fe" and c.val_2'length = 1 severity failure;
  assert c.val_2'element'length = 8 severity failure;
end behav;
