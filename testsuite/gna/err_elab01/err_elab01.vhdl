--  No crash after the error for the bound (which is not in the range).
package err_elab01_pkg is
  subtype el_t is bit_vector (0 downto -3);
  type arr_t is array (0 to 1) of el_t;
end err_elab01_pkg;

use work.err_elab01_pkg.all;

entity err_elab01 is
end err_elab01;

architecture behav of err_elab01 is
  signal s : arr_t;
begin
end behav;
