--  Predefined shift operators, with variable and constant counts.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shift01 is
  generic (len : positive := 6);
  port (v : bit_vector (len - 1 downto 0);
        n : integer range -20 to 20;
        n32 : integer;
        o_sll, c_sll, m_sll, w_sll : out bit_vector (len - 1 downto 0);
        o_srl, c_srl, m_srl, w_srl : out bit_vector (len - 1 downto 0);
        o_sla, c_sla, m_sla, w_sla : out bit_vector (len - 1 downto 0);
        o_sra, c_sra, m_sra, w_sra : out bit_vector (len - 1 downto 0);
        o_rol, c_rol, m_rol, w_rol : out bit_vector (len - 1 downto 0);
        o_ror, c_ror, m_ror, w_ror : out bit_vector (len - 1 downto 0);
        u_rol, u_ror : out unsigned (len - 1 downto 0);
        l_rol, l_ror : out std_logic_vector (len - 1 downto 0));
end shift01;

architecture behav of shift01 is
begin
  o_sll <= v sll n;
  c_sll <= v sll 2;
  m_sll <= v sll (-3);
  w_sll <= v sll n32;
  o_srl <= v srl n;
  c_srl <= v srl 2;
  m_srl <= v srl (-3);
  w_srl <= v srl n32;
  o_sla <= v sla n;
  c_sla <= v sla 2;
  m_sla <= v sla (-3);
  w_sla <= v sla n32;
  o_sra <= v sra n;
  c_sra <= v sra 2;
  m_sra <= v sra (-3);
  w_sra <= v sra n32;
  o_rol <= v rol n;
  c_rol <= v rol 2;
  m_rol <= v rol (-3);
  w_rol <= v rol n32;
  o_ror <= v ror n;
  c_ror <= v ror 2;
  m_ror <= v ror (-3);
  w_ror <= v ror n32;
  u_rol <= unsigned (to_stdlogicvector (v)) rol (-3);
  u_ror <= unsigned (to_stdlogicvector (v)) ror n;
  l_rol <= to_stdlogicvector (v) rol n;
  l_ror <= to_stdlogicvector (v) ror (-1);
end behav;
