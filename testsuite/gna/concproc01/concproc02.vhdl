entity concproc02 is end; architecture x of concproc02 is procedure two (variable p : inout integer; signal q : in integer) is begin p := p + q; assert p = 7 severity failure; report "done"; end; shared variable s : integer := 3; signal i : integer := 4;
begin b : block begin two (s, i); end block; end;
