entity child is
  generic (
    w : natural := 3;
    s : string := "abc";
    b : boolean := true;
    v : bit_vector (3 downto 0) := x"a";
    t : time := 3 ns);
  port (
    i : bit);
end child;

architecture behav of child is
begin
end behav;

entity repro is
  generic (
    g : natural := 5);
end repro;

architecture behav of repro is
  signal s : bit;
begin
  dut : entity work.child
    generic map (w => g + 1)
    port map (s);
end behav;
