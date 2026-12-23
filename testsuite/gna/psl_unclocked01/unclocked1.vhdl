library ieee;
use ieee.std_logic_1164.all;

entity unclocked1 is
  generic (max : natural := 7);
end unclocked1;

architecture behav of unclocked1 is
  signal a, b : bit := '0';
  signal n : natural := 0;
  signal v : std_logic_vector(2 downto 0) := "001";
begin
  process
  begin
    for i in 1 to max loop
      wait for 10 ns;
      n <= i;
      if i = 2 or i = 3 then
        a <= '1';
      else
        a <= '0';
      end if;
    end loop;
    wait;
  end process;

  b <= '1' when n > 1 else '0';
  v <= "100" when n = 5 else "001";

  --  No clock is needed as these properties depend only on the current values.
  assert1 : assert n < 6;
  assert2 : assert always n < 6;
  assert3 : assert always (a = '1' -> n < 4);
  assert4 : assert never (n = 6);
  assert5 : assert always onehot (v);
  assert6 : assert onehot (v);
  assert7 : assert always (b -> n > 0);

  assume1 : assume n < 6;
  assume2 : assume always n < 6;

  cover1 : cover {n = 4};
  cover2 : cover {n = 9};
end behav;
