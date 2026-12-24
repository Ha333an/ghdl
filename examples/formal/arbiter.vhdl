--  A round robin arbiter for 3 clients, with its PSL properties.
library ieee;
use ieee.std_logic_1164.all;

entity arbiter is
  generic (
    --  Set to true to insert a bug and see how it is found.
    broken : boolean := false);
  port (
    clk   : in  std_logic;
    req   : in  std_logic_vector (2 downto 0);
    grant : out std_logic_vector (2 downto 0));
end arbiter;

architecture rtl of arbiter is
  signal token : std_logic_vector (2 downto 0) := "001";
  signal gnt   : std_logic_vector (2 downto 0) := "000";
begin
  process (clk)
  begin
    if rising_edge (clk) then
      --  The token is given to the next client on each cycle.
      token <= token (1 downto 0) & token (2);
      if broken then
        gnt <= req;
      else
        gnt <= req and token;
      end if;
    end if;
  end process;

  grant <= gnt;

  default clock is rising_edge (clk);

  --  A property with parameters: B is true N cycles after A.
  property follows (boolean a, b; const n) is
    always (a -> next[n] (b));

  one_token : assert always (onehot (token) and countones (token) = 1);

  --  At most one client is served.
  one_grant : assert always onehot0 (gnt);

  --  The same property for each client.
  requested : assert forall k in {0 to 2} :
    always (gnt (k) = '1' -> prev (req (k)) = '1');

  served : assert follows (req (0) = '1' and token (0) = '1', gnt (0) = '1', 1);
  turn   : assert follows (token (0) = '1', token (0) = '1', 3);

  --  All the clients can be served one after the other.
  all_served : cover {gnt = "001"; gnt = "010"; gnt = "100"};
end rtl;
