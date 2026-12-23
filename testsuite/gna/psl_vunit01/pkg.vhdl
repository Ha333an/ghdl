package pkg is
  function max2 (a, b : natural) return natural;
end pkg;

package body pkg is
  function max2 (a, b : natural) return natural is
  begin
    if a > b then
      return a;
    else
      return b;
    end if;
  end max2;
end pkg;
