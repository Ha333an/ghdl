#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
synth_tb conv_out01 conv_out01_pkg.vhdl

echo "Test successful"
