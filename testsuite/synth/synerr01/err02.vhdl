entity err02 is port (a : bit; o : out natural); end;
architecture behav of err02 is
  type pn is access natural;
  function f (v : bit) return natural is
    procedure p (x : bit; r : out pn) is begin if x = '1' then r := new natural'(3); end if; end;
    variable q : pn;
  begin p (v, q); return q.all; end;
begin
  process (a) begin o <= f (a); end process;
end;
