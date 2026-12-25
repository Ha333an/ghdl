package use2_g is
  generic (type t);
end;
package use2 is
  package i is new work.use2_g generic map (t => unknown);
  use i.all;
end;
