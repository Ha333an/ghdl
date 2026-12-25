package disc1 is
  subtype s is bit;
  signal s : s;
  disconnect s : bit after 1 ns;
end disc1;
