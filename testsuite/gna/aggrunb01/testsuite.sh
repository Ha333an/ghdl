#! /bin/sh

. ../../testenv.sh

#  Not handled by the other back-ends.
if "$GHDL" --version | grep -q "JIT code generator"; then
  export GHDL_STD_FLAGS=--std=08
  for t in aggrunb01; do
    analyze $t.vhdl
    elab_simulate $t
    if "$GHDL" --version | grep -q "JIT code generator"; then
      "$GHDL" --elab-run $GHDL_STD_FLAGS --interp $t
    fi
  done

  clean
fi

echo "Test successful"
