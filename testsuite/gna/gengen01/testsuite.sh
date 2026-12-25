#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in gp1 gr1 gs4 gs5 gt1 gc; do
  analyze gengen01_$t.vhdl
  elab_simulate gengen01_$t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp gengen01_$t
  fi
done

clean

echo "Test successful"
