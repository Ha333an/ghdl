entity repro is
end repro;

architecture behav of repro is
  type my_t is (a, b);

  procedure p1 (n : natural) is
  begin
    report "p1";
    p1 (n);  -- Infinite
  end p1;

  function f1 (n : natural) return natural is
  begin
    return 1 + f1 (n + 1);  -- Infinite
  end f1;

  function f2 (n : natural) return natural is
    variable v : natural := f2 (n - 1); -- Infinite
  begin
    return v;
  end f2;

  function "and" (l, r : my_t) return my_t is
  begin
    return l and r;  -- Infinite
  end "and";

  --  Correct ones.
  function fact (n : natural) return natural is
  begin
    if n = 0 then
      return 1;
    end if;
    return n * fact (n - 1);
  end fact;

  function is_even (n : natural) return boolean is
  begin
    return n = 0 or not is_even (n - 1);
  end is_even;

  procedure p2 (n : natural) is
  begin
    case n is
      when 0 => null;
      when others => p2 (n - 1);
    end case;
  end p2;

  --  Overloaded.
  function fact (s : string) return natural is
  begin
    return fact (s'length);
  end fact;
begin
  process
  begin
    assert fact (5) = 120 severity failure;
    assert fact ("abc") = 6 severity failure;
    assert is_even (8) severity failure;
    p2 (3);
    wait;
  end process;
end behav;
