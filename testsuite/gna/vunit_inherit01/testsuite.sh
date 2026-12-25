#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze vu.vhdl
elab_simulate vu > vu.out
test $(grep -c "assertion error" vu.out) = 2
grep -q "@35ns" vu.out
grep -q "@45ns" vu.out

rm -f vu.out
clean

echo "Test successful"
