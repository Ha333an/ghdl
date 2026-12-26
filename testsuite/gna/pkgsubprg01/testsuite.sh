#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze pkgsubprg01.vhdl
elab_simulate pkgsubprg01

clean

echo "Test successful"
