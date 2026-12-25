entity mdimstr01 is generic (n : natural := 2); end;
architecture x of mdimstr01 is
 type t is array (0 to 1, 0 to n - 1) of bit; constant c : t := ("01", "10");
 type t2 is array (natural range <>, natural range <>) of bit; constant c2 : t2 (0 to 1, 1 to n) := ("01", "10");
begin assert c (0, 1) = '1' and c (1, 1) = '0' and c2 (0, 2) = '1' and c2 (1, 1) = '1' severity failure; end;
