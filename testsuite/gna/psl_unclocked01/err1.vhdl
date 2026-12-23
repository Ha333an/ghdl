entity err1 is
  port (a, b : bit);
end err1;

architecture behav of err1 is
begin
  --  A clock is needed.
  assert always (a = '1' -> next (b = '1'));
end behav;
