entity err02 is
  generic (d : natural := 0);
  port (i : natural range 0 to 1; o : out bit);
end err02;

architecture behav of err02 is
  --  The second dimension is null.
  type mem_t is array (0 to 1, 1 to d) of bit;
  signal mem : mem_t;
begin
  o <= mem (i, i);
end behav;
