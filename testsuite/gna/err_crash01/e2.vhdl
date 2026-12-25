package e2 is
  component comp is
    generic (g : bit_vector (3 downto 0));
    --  Attribute of an interface of the component.
    port (x : bit_vector (g'length11 downto 0));
  end component;
end package;
