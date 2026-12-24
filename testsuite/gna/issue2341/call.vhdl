entity call is
  port (inp, inp2 : bit; o1, o2, o3, o4 : out bit);
end;

architecture behav of call is
  signal s : bit;

  procedure copy_inp (signal o : out bit) is
  begin
    o <= inp and inp2;
    if inp = '1' then
      null;
    end if;
  end copy_inp;

  procedure copy (signal i : bit; signal o : out bit) is
  begin
    o <= i;
  end copy;

  procedure copy_both (signal i : bit; signal o : out bit) is
  begin
    o <= i and inp;
  end copy_both;

  procedure copy_wait (signal o : out bit) is
  begin
    loop
      o <= inp;
      wait on inp;
    end loop;
  end copy_wait;
begin
  copy_inp (o1);        --  Warnings for inp and inp2.
  copy (inp, o2);
  copy_both (inp, o3);
  copy_wait (o4);
  s <= inp;
end;
