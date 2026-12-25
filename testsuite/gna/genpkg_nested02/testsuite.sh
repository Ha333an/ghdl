#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in gnest01 gnest02 gnest03 gnest04; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

clean

echo "Test successful"
