#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
# Errors must be reported without crash.
for f in s1 s2 s3 s4 s5 s6 s7 s8 s9 s10; do
  if "$GHDL" --synth $GHDL_STD_FLAGS $f.vhdl -e > $f.log 2>&1; then
    echo "$f: failure expected"
    exit 1
  fi
  if ! grep -q ":error:" $f.log || grep -q "raised" $f.log; then
    cat $f.log
    exit 1
  fi
done

rm -f *.log
clean

echo "Test successful"
