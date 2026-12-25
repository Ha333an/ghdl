#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS="--std=08 -frelaxed"
for t in concproc01 concproc02 concproc03 concproc04; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    "$GHDL" --elab-run $GHDL_STD_FLAGS --interp $t
  fi
done

clean

echo "Test successful"
