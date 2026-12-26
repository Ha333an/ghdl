#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze qual1.vhdl
elab_simulate qual1
if "$GHDL" --version | grep -q "JIT code generator"; then
    "$GHDL" --elab-run $GHDL_STD_FLAGS --interp qual1
fi

clean

echo "Test successful"
