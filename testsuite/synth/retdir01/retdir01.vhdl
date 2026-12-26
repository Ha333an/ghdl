library ieee;
use ieee.std_logic_1164.all;

entity retdir01 is
  port (sel : std_logic;
        a, b : std_logic_vector (3 downto 0);
        o1, o2, o3 : out std_logic_vector (3 downto 0));
end retdir01;

architecture behav of retdir01 is
  subtype word is std_logic_vector (3 downto 0);

  --  Different directions.
  function f1 (c : std_logic; v : std_logic_vector) return std_logic_vector is
  begin
    if c = '1' then
      return v;
    end if;
    return std_logic_vector'("0110");
  end f1;

  --  Same direction.
  function f2 (c : std_logic; v, w : std_logic_vector) return std_logic_vector
  is
  begin
    if c = '1' then
      return v;
    end if;
    return w;
  end f2;

  --  The result is constrained.
  function f3 (c : std_logic; v : std_logic_vector) return word is
  begin
    if c = '1' then
      return v;
    end if;
    return "0110";
  end f3;
begin
  o1 <= f1 (sel, a);
  o2 <= f2 (sel, a, b);
  o3 <= f3 (sel, a);
end behav;
