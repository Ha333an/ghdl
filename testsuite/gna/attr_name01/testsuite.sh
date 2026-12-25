#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze attr_name01.vhdl
elab_simulate attr_name01
if "$GHDL" --version | grep -q "JIT code generator"; then
  elab_simulate --interp attr_name01
fi

clean

echo "Test successful"
