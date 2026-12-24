entity ent is
  generic (sev : natural := 2);
end entity;

architecture a of ent is
begin
  process
  begin
    report "Error world" severity severity_level'val (sev);
    wait for 1 ns;
    report "continue";
    wait;
  end process;
end;
