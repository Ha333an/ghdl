use work.gsub_pkg.all;
entity caseg is end;
architecture a of caseg is
begin
  process
  begin
case fz is when 3 => null; when others => assert false severity failure; end case;
 for i in 1 to fz loop cnt.add (1); end loop;
    assert cnt.get = 3 severity failure;
if f1 (0) = 10 then null; end if; while cnt.get < fz + 2 loop pz; end loop;
    assert cnt.get = 5 severity failure;
    report "ok"; wait;
  end process;
end;
