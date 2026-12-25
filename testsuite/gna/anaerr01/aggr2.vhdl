entity aggr2 is
end aggr2;

architecture behav of aggr2 is
  type t_matrix is array (0 to 1, 3 downto 1) of boolean;
  --  Choice 0 is out of range in both sub-aggregates.
  constant mat : t_matrix :=
    (0 => (3 => true, 2 => true, 1 => false, 0 => false),
     1 => (3 => true, 2 => false, 1 => true, 0 => false));
begin
end behav;
