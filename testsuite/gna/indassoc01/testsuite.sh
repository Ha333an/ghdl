#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze indassoc01.vhdl
elab_simulate indassoc01
if "$GHDL" --version | grep -q "JIT code generator"; then
  elab_simulate --interp indassoc01
fi

clean

echo "Test successful"
