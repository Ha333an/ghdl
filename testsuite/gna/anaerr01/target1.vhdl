entity target1 is
end target1;

architecture behav of target1 is
  function f (v : bit_vector (7 downto 0)) return bit_vector is
    variable res : bit_vector (7 downto 0);
  begin
    --  The function is not a variable.
    f := (others => '0');
    return res;
  end f;
begin
end behav;
