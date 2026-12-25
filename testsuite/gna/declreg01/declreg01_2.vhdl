--  Declaration (attr) in a declarative region (gsub).
use work.declreg01_xp.all;
entity declreg01_2 is generic (g : integer := 4);
end;
architecture a of declreg01_2 is procedure p generic (type tt;
  nn : integer) parameter (q : tt) is attribute at : integer;
  constant c : integer := 1;
  attribute at of c : constant is 7;
  begin assert c'at = 7 report "BAD" severity failure;
end;
  procedure pi is new p generic map (bit, 3);
  begin process begin
  pi ('1');
  wait;
end process;
end;
