entity mdimstr3 is
end;

architecture behav of mdimstr3 is
  type t is array (0 to 1, 0 to 1) of integer;
  constant c : t := ("01", "10");
  type u is array (0 to 1, 0 to 1) of unknown;
  constant d : u := ("01", "10");
begin
end;
