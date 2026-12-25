use work.gsub_pkg.all;
entity attr is end;
architecture a of attr is
  attribute foo : integer;
  function lfun is new g1 generic map (1);
  attribute foo of lfun : function is 5;
begin
  process
  begin
    assert lfun'foo = 5 severity failure;
    assert lfun (1) = 2 severity failure;
    report "ok"; wait;
  end process;
end;
