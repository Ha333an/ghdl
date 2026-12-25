entity im03 is generic (g : natural := 1); end;
architecture a of im03 is
  subtype small is integer range -1 to 1;
  signal n : integer := 7;
  signal y : natural;
begin
  process
    variable t : time := time'high;
    variable i : integer := integer'low;
  begin
    case g is
      when 1 =>
        t := t + 1 ns;
      when 2 =>
        i := -i;
      when others =>
        --  Check of a qualified expression.
        case small'(n) is
          when -1 => y <= 1;
          when 0 => y <= 2;
          when 1 => y <= 3;
        end case;
    end case;
    wait;
  end process;
end;
