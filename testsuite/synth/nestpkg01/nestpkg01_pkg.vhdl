package nestpkg01_gen is
  generic (type t; k : integer; function "+" (l : t; r : integer) return t);
  procedure add (i : t; o : out t);
  procedure add2 (signal i : in t; signal o : out t);
end;
package body nestpkg01_gen is
  procedure add (i : t; o : out t) is begin o := i + k; end;
  procedure add2 (signal i : in t; signal o : out t) is begin o <= i + 2 * k; end;
end;
