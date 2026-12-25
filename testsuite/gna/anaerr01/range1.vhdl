entity range1 is end;
architecture a of range1 is
  type t is array (natural range <>) of bit;
  type t2 is array (t range <>) of bit_vector;
  signal s : t2 (0 to 1)(0 to 3);
begin end;
