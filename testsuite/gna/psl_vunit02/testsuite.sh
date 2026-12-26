#! /bin/sh

. ../../testenv.sh

#  A vunit is ignored (with a warning) by the back-ends without a JIT.
export GHDL_STD_FLAGS=--std=08
analyze psl_vunit02.vhdl vu.psl
elab_simulate psl_vunit02

clean

echo "Test successful"
