package e12 is
  type pt is protected
    procedure p;
  end protected;
  --  Resolution not allowed.
  procedure merge (d0 : inout pt pt; d1 : inout pt);
end;
