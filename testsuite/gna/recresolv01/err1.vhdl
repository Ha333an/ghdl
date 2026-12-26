library ieee;
use ieee.std_logic_1164.all;

package err1 is
  type t is record
    d : std_ulogic;
  end record;
  subtype st is (d resolved, d resolved) t;
end err1;
