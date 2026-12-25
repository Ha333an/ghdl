#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
synth_tb nullsl01

#  An error is expected, not a crash.
for t in err01 err02; do
  synth_failure $t.vhdl -e $t 2>&1 | tee $t.log
  if grep -q "Bug occurred\|raised" $t.log || ! grep -q "error:" $t.log; then
    echo "$t: failure"
    exit 1
  fi
  rm $t.log
done

echo "Test successful"
