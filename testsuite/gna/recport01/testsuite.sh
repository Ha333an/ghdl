#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in recport01 recport02; do
  analyze $t.vhdl
  elab_simulate $t
done

clean

echo "Test successful"
