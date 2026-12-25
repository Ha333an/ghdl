use std.textio.all;

entity err11 is
  port (o : out natural);
end;

architecture behav of err11 is
  impure function f (name : string) return natural is
    file fd : text open read_mode is name (0 to 100);
  begin
    return 1;
  end f;
  constant c : natural := f ("err11.txt");
begin
  o <= c;
end behav;
