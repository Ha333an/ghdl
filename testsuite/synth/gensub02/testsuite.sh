#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
synth_tb gensub02 gensub02_pkg.vhdl

echo "Test successful"
