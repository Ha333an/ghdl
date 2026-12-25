package pkg is
  constant k : natural := 5;
end;

entity prot_decl01 is
end;

architecture behav of prot_decl01 is
  type prot is protected
    impure function get return natural;
  end protected;

  type prot is protected body
    use work.pkg.all;
    attribute att : natural;
    variable v : natural := k;
    attribute att of v : variable is 7;
    alias av is v;
    alias nat is natural;
    variable w : nat := v'att + 1;
    group grp is (variable, variable);
    group g1 : grp (v, w);

    impure function get return natural is
    begin
      av := av + 1;
      return v * 100 + w;
    end get;
  end protected body;

  shared variable p : prot;
begin
  process
  begin
    assert p.get = 608 severity failure;
    assert p.get = 708 severity failure;
    wait;
  end process;
end;
