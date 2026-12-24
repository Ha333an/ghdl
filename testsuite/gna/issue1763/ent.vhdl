library lib1;
use lib1.pkg.all;

entity ent is
end;

architecture a of ent is
begin
  assert c = 5 severity failure;
end;
