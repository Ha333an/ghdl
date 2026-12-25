use work.gsub_pkg.all;
entity group1 is end;
architecture a of group1 is
  group gt is (function <>);
 group gg : gt (f1);
begin
  process
  begin
    report "ok"; wait;
  end process;
end;
