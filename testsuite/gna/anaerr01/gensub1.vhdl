package gensub1 is
  function l generic (k : natural) return natural;
  function m is new l1 [return natural] generic map (10);
  function n is new l [natural return natural] generic map (10);
end gensub1;
