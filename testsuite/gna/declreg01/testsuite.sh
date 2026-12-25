#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze declreg01_pkg.vhdl
for i in 1 2 3 4 5 6 7 8 9; do
  t=declreg01_$i
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

clean

echo "Test successful"
