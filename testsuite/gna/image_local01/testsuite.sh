#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in img01 img02 img03 img04 img05 img06 img07 img08 img09 img10 img11 img12; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

clean

echo "Test successful"
