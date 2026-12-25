entity xn is
end xn;

architecture behav of xn is
  type str_acc is access string;
begin
  process
    variable a, b : boolean := false;
    variable x, y : bit := '0';
    variable s : str_acc;
  begin
    for i in boolean loop
      for j in boolean loop
        a := i;
        b := j;
        assert (a xnor b) = (a = b) severity failure;
        x := bit'val (boolean'pos (i));
        y := bit'val (boolean'pos (j));
        assert ((x xnor y) = '1') = (x = y) severity failure;
      end loop;
    end loop;
    report "xnor ok";
    --  An error, but not a crash.
    report natural'image (s.all'length);
    wait;
  end process;
end behav;
