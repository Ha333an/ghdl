#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
if ! "$GHDL" --version | grep -q "JIT code generator"; then
  echo "Test skipped (no JIT)"
  exit 0
fi

analyze xn.vhdl
if "$GHDL" -r --interp $GHDL_STD_FLAGS xn > xn.log 2>&1; then
  echo "failure expected"
  exit 1
fi
grep -q "xnor ok" xn.log
grep -q "NULL access dereferenced" xn.log
if grep -q "raised" xn.log; then
  cat xn.log
  exit 1
fi

rm -f xn.log
clean

echo "Test successful"
