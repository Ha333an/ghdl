entity attr_name01 is end;
architecture behav of attr_name01 is
  signal foo : natural := 2;
begin
  process
    variable a : natural := 1;
  begin
    --  Index and slice of the result of name attributes.
    assert natural'simple_name (a) = 'n' severity failure;
    assert foo'simple_name (foo) = 'o' severity failure;
    assert natural'simple_name (a to 3) = "nat" severity failure;
    assert foo'path_name (a) = ':' severity failure;
    assert foo'path_name (a to 4) = ":att" severity failure;
    assert foo'instance_name (a to 4) = ":att" severity failure;
    assert foo'simple_name = "foo" severity failure;
    report "ok";
    wait;
  end process;
end;
