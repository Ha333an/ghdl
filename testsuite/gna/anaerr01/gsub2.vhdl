package gsub2_p is
  generic (type t; function id (a : t) return t);
end;
package gsub2 is
  package p1 is new work.gsub2_p generic map (t => bit, id => 4);
end;
