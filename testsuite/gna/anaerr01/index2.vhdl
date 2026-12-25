entity index2 is end; architecture a of v0 is
  function f (v : bit_vector (3 downto 0)) return bit is begin return v (0); end;
begin
  assert f (v('0') => '1', v(1) => '1', v(2) => '0', v(3) => '0') = '1';
  assert f (v(2**40) => '1', v(1) => '1', v(2) => '0', v(3) => '0') = '1';
  assert f (v(1/0) => '1', v(1) => '1', v(2) => '0', v(3) => '0') = '1';
  assert f (v(foo) => '1', v(1) => '1', v(2) => '0', v(3) => '0') = '1';
end;
