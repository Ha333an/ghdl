#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
synth_tb nestpkg01 nestpkg01_pkg.vhdl

echo "Test successful"
