#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze recresolv01.vhdl
elab_simulate recresolv01

#  Also check the printer.
"$GHDL" reprint $GHDL_STD_FLAGS recresolv01.vhdl > reprint.vhdl
# In the order of the sources.
grep -q "is (d (resolved), u (resolved), en resolved, n sum" reprint.vhdl
analyze reprint.vhdl
elab_simulate recresolv01

# Before the analysis, also for constraints without resolution.
"$GHDL" fmt $GHDL_STD_FLAGS recresolv01.vhdl > reprint.vhdl
analyze reprint.vhdl
elab_simulate recresolv01
"$GHDL" fmt $GHDL_STD_FLAGS recresolv02.vhdl > reprint.vhdl
grep -q "u (0 to n), w (1 to n)" reprint.vhdl
rm -f reprint.vhdl

analyze recresolv02.vhdl
elab_simulate recresolv02

analyze_failure err1.vhdl
analyze_failure err2.vhdl
analyze_failure err3.vhdl

clean

echo "Test successful"
