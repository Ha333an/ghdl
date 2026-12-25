library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity indassoc01 is
  port (clk, rst : std_logic;
        a, b : std_logic_vector (3 downto 0);
        sel : std_logic_vector (1 downto 0);
        r1 : out std_logic_vector (3 downto 0);
        c1 : out std_logic;
        q1 : out std_logic_vector (3 downto 0);
        q2 : out std_logic_vector (3 downto 0);
        q3 : out std_logic_vector (7 downto 0);
        r4 : out std_logic_vector (3 downto 0);
        r5 : out std_logic_vector (3 downto 0);
        r6 : out std_logic);
end;

architecture behav of indassoc01 is
  type rec is record
    v : std_logic_vector (3 downto 0);
    e : std_logic;
  end record;

  --  All the elements are assigned.
  procedure inc (inp : std_logic_vector (3 downto 0);
                 signal res : out std_logic_vector (4 downto 0))
  is
    alias ainp : std_logic_vector(inp'length - 1 downto 0) is inp;
    alias ares : std_logic_vector(res'length - 1 downto 0) is res;
    variable carry : std_logic;
  begin
    carry := '1';
    for i in ares'reverse_range loop
      if i <= ainp'left then
        ares (i) <= ainp (i) xor carry;
        carry := ainp (i) and carry;
      else
        ares (i) <= carry;
        carry := '0';
      end if;
    end loop;
  end inc;

  --  Some elements may be assigned.
  procedure part (s : std_logic_vector (1 downto 0);
                  v : std_logic_vector (3 downto 0);
                  signal res : out std_logic_vector (7 downto 0)) is
  begin
    case s is
      when "00" => res (3 downto 0) <= v;
      when "01" => res (6 downto 3) <= v;
      when "10" => null;
      when others => res <= v & not v;
    end case;
  end part;

  --  The signal is read.
  procedure acc (en : std_logic;
                 v : std_logic_vector (3 downto 0);
                 signal res : inout rec) is
  begin
    if en = '1' then
      res.v <= std_logic_vector (unsigned (res.v) + unsigned (v));
      res.e <= not res.e;
    end if;
  end acc;

  --  Variables.
  procedure swp (x : inout std_logic_vector (0 to 7); o : out rec;
                 en : std_logic) is
  begin
    if en = '1' then
      x := x (4 to 7) & x (0 to 3);
    end if;
    o.v := x (2 to 5);
    o.e := x (0) xor x (7);
  end swp;

  signal h, l : std_logic_vector (3 downto 0);
  signal cnt : std_logic_vector (3 downto 0);
  signal tog : std_logic;
begin
  inc (a, res (3 downto 0) => r1, res (4) => c1);

  process (clk)
  begin
    if rising_edge (clk) then
      if rst = '1' then
        h <= "0000";
        l <= "0000";
        cnt <= "0000";
        tog <= '0';
      else
        --  Overwritten by the procedure for some elements.
        l <= b;
        part (sel, a, res (7 downto 4) => h, res (3 downto 0) => l);
        acc (sel (0), a, res.e => tog, res.v => cnt);
      end if;
    end if;
  end process;
  q1 <= h;
  q2 <= l;
  q3 <= "000" & tog & cnt;

  process (a, b, sel)
    variable p, q, z : std_logic_vector (3 downto 0);
    variable e : std_logic;
  begin
    p := a;
    q := b;
    swp (x (4 to 7) => q, x (0 to 3) => p, o.v => z, o.e => e, en => sel (1));
    r4 <= p xor z;
    r5 <= q;
    r6 <= e;
  end process;
end;
