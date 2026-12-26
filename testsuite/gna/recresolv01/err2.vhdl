library ieee;
use ieee.std_logic_1164.all;

package err2 is
  type t is record
    d : std_ulogic;
  end record;
  subtype st is (z resolved) t;
end err2;
