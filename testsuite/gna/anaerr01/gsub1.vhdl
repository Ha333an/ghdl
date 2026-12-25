package gsub1_pkg is
  generic (type atyp;
           function plus (a : atyp) return natural is <>);
  function wrap (a : atyp) return natural;
end gsub1_pkg;

entity gsub1 is
end gsub1;

architecture behav of gsub1 is
  function plus (a : bit_vector) return natural is
  begin
    return a'length;
  end plus;

  --  Profile of plus doesn't match.
  package my_pkg is new work.gsub1_pkg generic map (atyp => natural,
                                                    plus => open);
begin
end behav;
