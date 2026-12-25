package gpkg1_p is generic (type t; n : natural); end;
entity gpkg1 is end;
architecture a of gpkg1 is
  package i is new work.gpkg1_p generic map (3);
begin end;
