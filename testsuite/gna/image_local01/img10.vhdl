package img10_pkg is
package p0 is 
type se is (sone, stwo, sthree);
 type sph is range 0 to 1000 units su; sk = 10 su; end units;
 type sar is array (natural range <>) of bit;
function f return string;
end;
package g1 is generic (m : integer);

type se is (sone, stwo, sthree);
 type sph is range 0 to 1000 units su; sk = 10 su; end units;
 type sar is array (natural range <>) of bit;
function f return string;
end;
package g2 is generic (type t; m : integer);

type se is (sone, stwo, sthree);
 type sph is range 0 to 1000 units su; sk = 10 su; end units;
 type sar is array (natural range <>) of bit;
function f return string;
end;
package i1 is new g1 generic map (1);
package i2 is new g2 generic map (bit, 2);
end;
package body img10_pkg is
package body p0 is
type be is (bone, btwo, bthree);
 type bph is range 0 to 1000 units bu; bk = 10 bu; end units;
 type bar is array (natural range <>) of bit;
function f return string is
type le is (lone, ltwo, lthree);
 type lph is range 0 to 1000 units lu; lk = 10 lu; end units;
 type lar is array (natural range <>) of bit;
begin return se'image (stwo) & sph'image (20 su) & be'image (btwo) & bph'image (20 bu) & le'image (ltwo) & lph'image (20 lu); end;
type prot is protected
 impure function g return string; end protected;
type prot is protected body
type qe is (qone, qtwo, qthree);
 type qph is range 0 to 1000 units qu; qk = 10 qu; end units;
 type qar is array (natural range <>) of bit;

 impure function g return string is begin return qe'image (qtwo) & qph'image (20 qu); end; end protected body;
end;
package body g1 is
type be is (bone, btwo, bthree);
 type bph is range 0 to 1000 units bu; bk = 10 bu; end units;
 type bar is array (natural range <>) of bit;
function f return string is
type le is (lone, ltwo, lthree);
 type lph is range 0 to 1000 units lu; lk = 10 lu; end units;
 type lar is array (natural range <>) of bit;
begin return se'image (stwo) & sph'image (20 su) & be'image (btwo) & bph'image (20 bu) & le'image (ltwo) & lph'image (20 lu); end;
type prot is protected
 impure function g return string; end protected;
type prot is protected body
type qe is (qone, qtwo, qthree);
 type qph is range 0 to 1000 units qu; qk = 10 qu; end units;
 type qar is array (natural range <>) of bit;

 impure function g return string is begin return qe'image (qtwo) & qph'image (20 qu); end; end protected body;
end;
package body g2 is
type be is (bone, btwo, bthree);
 type bph is range 0 to 1000 units bu; bk = 10 bu; end units;
 type bar is array (natural range <>) of bit;
function f return string is
type le is (lone, ltwo, lthree);
 type lph is range 0 to 1000 units lu; lk = 10 lu; end units;
 type lar is array (natural range <>) of bit;
begin return se'image (stwo) & sph'image (20 su) & be'image (btwo) & bph'image (20 bu) & le'image (ltwo) & lph'image (20 lu); end;
type prot is protected
 impure function g return string; end protected;
type prot is protected body
type qe is (qone, qtwo, qthree);
 type qph is range 0 to 1000 units qu; qk = 10 qu; end units;
 type qar is array (natural range <>) of bit;

 impure function g return string is begin return qe'image (qtwo) & qph'image (20 qu); end; end protected body;
end;
end;
use work.img10_pkg.all;
entity img10 is end;
architecture a of img10 is
begin
process begin
assert p0.se'image (p0.stwo) & p0.sph'image (20 p0.su) = "stwo20 su" severity failure;
assert p0.f = "stwo20 su" & "btwo20 bu" & "ltwo20 lu" severity failure;
assert i1.se'image (i1.stwo) & i1.sph'image (20 i1.su) = "stwo20 su" severity failure;
assert i1.f = "stwo20 su" & "btwo20 bu" & "ltwo20 lu" severity failure;
assert i2.se'image (i2.stwo) & i2.sph'image (20 i2.su) = "stwo20 su" severity failure;
assert i2.f = "stwo20 su" & "btwo20 bu" & "ltwo20 lu" severity failure;
report "ok"; wait; end process;
end;
