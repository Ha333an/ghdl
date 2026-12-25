entity pslcomment01 is
  port (clk, a : in bit);
end pslcomment01;

architecture behav of pslcomment01 is
begin
  /* psl assert always a = '1' @(rising_edge (clk)); */
  /* pslx: an ordinary comment */
  /**/
  -- psl assert always a = '1' @(rising_edge (clk));
end behav;
