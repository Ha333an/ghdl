#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
tests=gensub_type01
if "$GHDL" --version | grep -q "JIT code generator"; then
  #  Entities with generic types.
  tests="$tests gensub_type02"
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
