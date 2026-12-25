entity img02 is end;
architecture a of img02 is
begin
  process 
      type ph is range 0 to 1000 units u; k = 10 u; end units;
    procedure p (n : integer) is
      type ph is range 0 to 1000 units u; k = 10 u; end units;
      variable v : ph := 2 k;
    begin
      assert ph'image (v) = "20 u" severity failure;
      assert ph'value ("3 k") = 30 u severity failure;
    end;
  begin
      assert ph'image (2 k) = "20 u" severity failure;
    p (3); p (-4);
    report "ok"; wait;
  end process;
end;
