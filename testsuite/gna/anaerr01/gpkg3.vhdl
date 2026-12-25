package gpkg3 is
  generic (w : gpkg3 := 8);
end;
package gpkg3_o is
  generic (package ip is new work.gpkg3 generic map (<>));
end;
package gpkg3_i is new work.gpkg3 generic map (w => 8);
package gpkg3_oi is new work.gpkg3_o generic map (ip => work.gpkg3_i);
