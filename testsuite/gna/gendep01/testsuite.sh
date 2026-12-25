#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

#  Generic subprograms in entities are supported only with the JIT.
tests="1 2 4 5"
if "$GHDL" --version | grep -q "JIT code generator"; then
  tests="1 2 3 4 5"
fi

for i in $tests; do
  t=gendep01_$i
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done
clean

for f in err1 err2 err3; do
  analyze_failure $f.vhdl 2>&1 | tee $f.log
  if grep -q "Bug occurred" $f.log; then
    echo "$f crashed"
    exit 1
  fi
  grep -q ":error: " $f.log
  rm -f $f.log
done
clean

echo "Test successful"
