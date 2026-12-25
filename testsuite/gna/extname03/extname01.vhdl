package xgp is generic (init : integer); signal gs : integer := init; constant gc : integer := init * 2; package sub is signal ss : integer := 77; end; end;
entity xsub is generic (g : integer := 5); port (i : in integer; o : out integer); constant ec : integer := 11; signal es : integer := 12; package ep is signal eps : integer := 13; end; end;
architecture a of xsub is
  use work.all; use std.textio.all; attribute keep : string; attribute keep of a : architecture is "x";
  type st is (s0, s1); component cc is end component; for all : cc use open; function f return integer is begin return 1; end;
  package lp is signal ls : integer := 21; constant lc : integer := 22; package lp2 is signal l2 : integer := 23; end; end;
  package ip is new work.xgp generic map (31); package ip2 is new work.xgp generic map (41); use lp.all;
  signal s : integer := 6; shared variable dummy : integer;
begin
  o <= i + 1; process begin wait; end process;
  cg : case g generate when 5 => use std.textio.all; signal c : integer := 50; begin k : block is use std.textio.all; signal b : integer := 51; begin end block; end; when others => signal c : integer := 52; begin end; end generate;
  ig : if g = 1 generate signal n : integer := 60; begin elsif l2 : g = 5 generate signal n : integer := 61; begin end l2; else generate signal n : integer := 62; begin end; end generate;
  fg : for k in 3 downto 1 generate use std.textio.all; signal n : integer := 70 + k; begin end generate;
end;
entity extname01 is end; architecture x of extname01 is
  signal i, o, o2 : integer := 0; signal top : integer := 1; use std.textio.all;
begin
  d : entity work.xsub port map (i, o); e : entity work.xsub generic map (g => 1) port map (i, o2);
  process begin
   assert <<signal d.s : integer>> = 6 severity failure;
   assert <<signal .extname01.d.i : integer>> = 0 severity failure;
   assert <<constant d.g : integer>> = 5 and <<constant e.g : integer>> = 1 severity failure;
   assert <<constant d.ec : integer>> = 11 and <<signal d.es : integer>> = 12 severity failure;
   assert <<signal d.cg.c : integer>> = 50 and <<signal e.cg.c : integer>> = 52 severity failure;
   assert <<signal d.cg.k.b : integer>> = 51 severity failure;
   assert <<signal d.ig.n : integer>> = 61 and <<signal e.ig.n : integer>> = 60 severity failure;
   assert <<signal d.fg(3).n : integer>> = 73 and <<signal d.fg(1).n : integer>> = 71 severity failure;
   assert <<signal d.lp.ls : integer>> = 21 and <<constant d.lp.lc : integer>> = 22 severity failure;
   assert <<signal d.lp.lp2.l2 : integer>> = 23 severity failure;
   assert <<signal d.ep.eps : integer>> = 13 severity failure;
   assert <<signal d.ip.gs : integer>> = 31 and <<signal d.ip2.gs : integer>> = 41 and <<constant e.ip.gc : integer>> = 62 severity failure;
   assert <<signal d.ip.sub.ss : integer>> = 77 severity failure;
   <<signal d.ip.gs : integer>> <= force 99; <<signal d.lp.ls : integer>> <= force 98; wait for 1 ns;
   assert <<signal d.ip.gs : integer>> = 99 and <<signal e.ip.gs : integer>> = 31 and <<signal d.lp.ls : integer>> = 98 severity failure;
   report "done"; wait; end process;
end;
