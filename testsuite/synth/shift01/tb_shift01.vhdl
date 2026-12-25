library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_shift01 is
  generic (len : positive := 6);
end tb_shift01;

architecture behav of tb_shift01 is
  subtype vec is bit_vector (len - 1 downto 0);
  type vec_array is array (0 to 3) of vec;
  signal v : vec;
  signal n : integer range -20 to 20;
  signal o_sll, o_srl, o_sla, o_sra, o_rol, o_ror : vec;
  signal c_sll, c_srl, c_sla, c_sra, c_rol, c_ror : vec;
  signal m_sll, m_srl, m_sla, m_sra, m_rol, m_ror : vec;
  signal w_sll, w_srl, w_sla, w_sra, w_rol, w_ror : vec;
  signal u_rol, u_ror : unsigned (len - 1 downto 0);
  signal l_rol, l_ror : std_logic_vector (len - 1 downto 0);
begin
  dut : entity work.shift01
    port map (
      v => v, n => n, n32 => n,
      o_sll => o_sll, c_sll => c_sll, m_sll => m_sll, w_sll => w_sll,
      o_srl => o_srl, c_srl => c_srl, m_srl => m_srl, w_srl => w_srl,
      o_sla => o_sla, c_sla => c_sla, m_sla => m_sla, w_sla => w_sla,
      o_sra => o_sra, c_sra => c_sra, m_sra => m_sra, w_sra => w_sra,
      o_rol => o_rol, c_rol => c_rol, m_rol => m_rol, w_rol => w_rol,
      o_ror => o_ror, c_ror => c_ror, m_ror => m_ror, w_ror => w_ror,
      u_rol => u_rol, u_ror => u_ror, l_rol => l_rol, l_ror => l_ror);

  process
    --  Reference: shift by one position at a time.
    function ref (op : string; val : vec; cnt : integer) return vec
    is
      variable res : vec := val;
      variable left : boolean;
    begin
      case op is
        when "sll" | "sla" | "rol" => left := cnt > 0;
        when others => left := cnt < 0;
      end case;
      for i in 1 to abs cnt loop
        if left then
          case op is
            when "sll" | "srl" => res := res (len - 2 downto 0) & '0';
            when "sla" | "sra" => res := res (len - 2 downto 0) & res (0);
            when others => res := res (len - 2 downto 0) & res (len - 1);
          end case;
        else
          case op is
            when "sll" | "srl" => res := '0' & res (len - 1 downto 1);
            when "sla" | "sra" => res := res (len - 1) & res (len - 1 downto 1);
            when others => res := res (0) & res (len - 1 downto 1);
          end case;
        end if;
      end loop;
      return res;
    end ref;

    procedure check (op : string; res : vec_array) is
    begin
      assert res (0) = ref (op, v, n) and res (1) = ref (op, v, 2)
        and res (2) = ref (op, v, -3) and res (3) = ref (op, v, n)
        report op & " error for " & to_string (v) & " " & integer'image (n)
        severity failure;
    end check;

    variable vv : vec;
  begin
    for k in 0 to 2**len - 1 loop
      for b in vv'range loop
        vv (b) := bit'val ((k / 2**b) mod 2);
      end loop;
      v <= vv;
      for i in -20 to 20 loop
        n <= i;
        wait for 1 ns;
        check ("sll", (o_sll, c_sll, m_sll, w_sll));
        check ("srl", (o_srl, c_srl, m_srl, w_srl));
        check ("sla", (o_sla, c_sla, m_sla, w_sla));
        check ("sra", (o_sra, c_sra, m_sra, w_sra));
        check ("rol", (o_rol, c_rol, m_rol, w_rol));
        check ("ror", (o_ror, c_ror, m_ror, w_ror));
        assert to_bitvector (std_logic_vector (u_rol)) = ref ("rol", v, -3)
          and to_bitvector (std_logic_vector (u_ror)) = ref ("ror", v, i)
          and to_bitvector (l_rol) = ref ("rol", v, i)
          and to_bitvector (l_ror) = ref ("ror", v, -1)
          report "ieee rotation error" severity failure;
      end loop;
    end loop;
    report "shift01 ok";
    wait;
  end process;
end behav;
