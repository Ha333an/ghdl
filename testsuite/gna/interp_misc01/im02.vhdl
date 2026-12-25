package im02_pkg is
  type ctr_t is protected
    procedure set (v : integer);
    impure function get return integer;
  end protected ctr_t;
end package;
package body im02_pkg is
  type ctr_t is protected body
    variable x : integer := 42;
    procedure set (v : integer) is begin x := v; end procedure;
    impure function get return integer is begin return x; end function;
  end protected body ctr_t;
end package body;

entity im02_sub is end;
architecture a of im02_sub is
  shared variable c : work.im02_pkg.ctr_t;
begin
end;

entity im02 is end;
architecture a of im02 is
begin
  h0 : entity work.im02_sub;
  process
  begin
    --  External name of a protected object.
    assert << variable h0.c : work.im02_pkg.ctr_t >>.get = 42 severity failure;
    << variable h0.c : work.im02_pkg.ctr_t >>.set (5);
    assert << variable h0.c : work.im02_pkg.ctr_t >>.get = 5 severity failure;
    wait;
  end process;
end;
