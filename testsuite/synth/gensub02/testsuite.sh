#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
#  Entities with generic subprograms are expanded only by the JIT.
if "$GHDL" --version | grep -q "JIT code generator"; then
  synth_tb gensub02 gensub02_pkg.vhdl
fi

echo "Test successful"
