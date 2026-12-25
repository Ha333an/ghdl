#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08
analyze incbind01.vhdl
for t in incbind01_cfg; do
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    "$GHDL" --elab-run $GHDL_STD_FLAGS --interp $t
  fi
done

clean

echo "Test successful"
