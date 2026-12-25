entity vunit2 is end;
architecture a of vunit2 is
  signal clk : bit;
begin
end;
vunit vu (vunit2 (a)) {
  inherit f (clk);
}
