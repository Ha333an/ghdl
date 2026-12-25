package gpkg2_pkg is
  generic (n : positive := 8; a : positive := 3);
  subtype word is bit_vector (n - 1 downto 0);
end gpkg2_pkg;

entity gpkg2 is
  generic (n : natural := 3;
           --  'a' is not declared.
           package pkg is new work.gpkg2_pkg generic map (n => n, a => a));
  port (i : in pkg.word);
end gpkg2;
