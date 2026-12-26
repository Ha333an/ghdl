library ieee;
use ieee.std_logic_1164.all;

package err3 is
  type t is record
    d : std_ulogic;
  end record;
  subtype st is (resolved) t;
end err3;
