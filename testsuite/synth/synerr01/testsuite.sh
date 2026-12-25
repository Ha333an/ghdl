#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
#  An error is expected, not a crash.
for t in err01 err02 err03 err04 err05 err06 err07 err08 \
  err09 err10 err11; do
  synth_failure $t.vhdl -e $t 2>&1 | tee $t.log
  if grep -q "Bug occurred\|raised" $t.log || ! grep -q "error:" $t.log; then
    echo "$t: failure"
    exit 1
  fi
  rm $t.log
done

echo "Test successful"
