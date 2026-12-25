package gp is generic (type t; k : t; function f (x : t) return t); constant c : t := k; end;
package gg is generic (package q is new work.gp generic map (t => integer, k => 5, f => open)); function chk return boolean; end;
package body gg is function chk return boolean is variable v : q.t := q.k; begin v := q.f (q.c); return true; end; end;
