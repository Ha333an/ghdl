#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08
analyze restrict1.vhdl
elab_simulate restrict1

clean

echo "Test successful"
