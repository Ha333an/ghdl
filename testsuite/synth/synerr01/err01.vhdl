use std.env.all;
entity err01 is port (a : bit; o : out bit); end;
architecture behav of err01 is begin
  process (a) begin o <= a; finish; end process;
end;
