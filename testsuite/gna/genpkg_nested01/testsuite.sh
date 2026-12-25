#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in npkg01 npkg02 npkg03; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

clean

echo "Test successful"
