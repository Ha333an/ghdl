entity sub is
  generic (function f (a : integer) return integer);
  port (i : in integer; o : out integer);
end;
architecture a of sub is begin o <= f (i); end;

entity e10 is end;
architecture behav of e10 is
  function inc (a : integer) return integer is begin return a + 1; end inc;
  component sub is
    generic (function f (a : integer) return integer);
    port (i : in integer; o : out integer);
  end component;
  signal i, o1 : integer;
begin
  --  SUB is not a port.
  u1 : sub generic map (f => inc) port map (i => i, sub => o1);
end;
