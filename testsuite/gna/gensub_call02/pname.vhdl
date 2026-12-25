use work.gsub_pkg.all;
entity pname is end;
architecture a of pname is
begin
  process
  begin
report f1'path_name; report f1'instance_name; report f1'simple_name;
    report "ok"; wait;
  end process;
end;
