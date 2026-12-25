#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in conv_out01 conv_out02; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

analyze_failure err01.vhdl

clean

echo "Test successful"
