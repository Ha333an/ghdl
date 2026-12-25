#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
tests=gnest02
if "$GHDL" --version | grep -q "JIT code generator"; then
  #  The other back-ends elaborate the body of the instance too early.
  tests="$tests gnest01 gnest03 gnest04"
fi
for t in $tests; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

clean

echo "Test successful"
