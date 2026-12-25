package wave2 is end;
package body wave2 is
  type rec is record a, b : bit; end record;
  procedure p (signal r : out rec; v : bit) is
  begin
    (r.a, r.b) <= p;
  end;
end;
