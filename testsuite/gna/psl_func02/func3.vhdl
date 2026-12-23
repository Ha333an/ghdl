library ieee;
use ieee.std_logic_1164.all;

entity func3 is
end func3;

architecture behav of func3 is
  signal clk : std_logic := '0';
  signal s : std_logic := 'U';
  signal v : std_logic_vector(3 downto 0) := "0000";
  signal bv : bit_vector(0 to 6) := "0000000";
  signal b : bit;
  signal e : std_logic_vector(0 downto 1);

  signal ones, bones, unk : natural := 0;
  signal unk_p : natural := 0;
  signal cyc : natural := 0;

  function image (n : natural) return bit_vector is
    variable res : bit_vector(0 to 6);
    variable t : natural := n;
  begin
    for i in res'range loop
      if t mod 2 = 1 then
        res (i) := '1';
      end if;
      t := t / 2;
    end loop;
    return res;
  end image;
begin
  clk <= not clk after 5 ns when now < 42000 ns;

  --  All the values for V.
  process (clk)
    variable t, o, u, bo : natural;
    variable x : std_logic;
    variable bx : bit_vector(0 to 6);
  begin
    if rising_edge (clk) then
      t := cyc;
      o := 0;
      u := 0;
      for i in v'range loop
        x := std_logic'val (t mod 8);
        t := t / 8;
        v (i) <= x;
        case x is
          when '1' | 'H' => o := o + 1;
          when '0' | 'L' => null;
          when others => u := u + 1;
        end case;
      end loop;
      ones <= o;
      unk <= u;
      unk_p <= unk;
      s <= x;

      bx := image (cyc mod 128);
      bo := 0;
      for i in bx'range loop
        if bx (i) = '1' then
          bo := bo + 1;
        end if;
      end loop;
      bv <= bx;
      bones <= bo;
      cyc <= cyc + 1;
    end if;
  end process;

  default clock is rising_edge (clk);

  ones1 : assert always countones (v) = ones;
  ones2 : assert always countones (bv) = bones;
  ones3 : assert always countones (e) = 0;
  ones4 : assert always countones (v (1 downto 0)) <= countones (v);
  ones5 : assert always (onehot (v) -> countones (v) = 1);
  ones6 : assert always (countones (bv) <= 1 -> onehot0 (bv));

  unk1 : assert always (isunknown (v) -> unk > 0);
  unk2 : assert always (unk > 0 -> isunknown (v));
  unk3 : assert always not isunknown (bv);
  unk4 : assert always (cyc > 0 -> (isunknown (s) -> to_x01 (s) = 'X'));
  unk5 : assert always (to_x01 (s) = 'X' -> isunknown (s));
  unk6 : assert always not isunknown (b);
  unk7 : assert always not isunknown (e);
  unk8 : assert always (cyc > 1 and prev (isunknown (v)) -> unk_p > 0);
  unk9 : assert always (cyc > 1 and unk_p > 0 -> prev (isunknown (v)));
end behav;
