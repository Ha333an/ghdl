package pkg is
  signal psig1, psig2 : bit;
end pkg;

entity sub is
  port (clk : bit);
end sub;

architecture behav of sub is
  signal mem : bit_vector (0 to 63);
  signal cnt : bit;
begin
  inner : block
    signal deep : bit;
  begin
    deep <= clk;
  end block;
  cnt <= clk;
end behav;

entity top is
end top;

use work.pkg.all;

architecture behav of top is
  signal clk : bit;
  signal big : bit_vector (0 to 127);
begin
  u1 : entity work.sub port map (clk);
  u2 : entity work.sub port map (clk);
  clk <= '1' after 1 ns;
  psig1 <= clk;
end behav;
