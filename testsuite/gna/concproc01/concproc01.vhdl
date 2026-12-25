entity concproc01 is end; architecture x of concproc01 is procedure two (variable p : inout integer; q : in integer) is begin p := p + q; assert p = 7 severity failure; report "done"; end; shared variable s : integer := 3;
begin two (s, 4); end;
