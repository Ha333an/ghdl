#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
# Errors must be reported without crash.
for f in e1 e2 e4 e5 e6 e7 e8 e9 e10 e11 e12 e13 e14 e15 e16 e17; do
  if "$GHDL" -a $GHDL_STD_FLAGS $f.vhdl > $f.log 2>&1; then
    echo "$f: failure expected"
    exit 1
  fi
  if ! grep -q ":error:" $f.log || grep -q "raised" $f.log; then
    cat $f.log
    exit 1
  fi
done

grep -q "label is not allowed" e15.log

rm -f *.log
clean

echo "Test successful"
