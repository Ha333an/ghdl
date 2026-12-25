#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
synth_tb rom03
synth_tb rom04
synth_tb rom05

echo "Test successful"
