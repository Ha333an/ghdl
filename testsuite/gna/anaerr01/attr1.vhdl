library ieee;
entity attr1 is end;
architecture a of attr1 is
  attribute t : string;
  attribute t of ieee : architecture is "x";
begin end;
