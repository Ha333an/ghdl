#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
synth_only nullsh01
analyze syn_nullsh01.vhdl
clean

echo "Test successful"
