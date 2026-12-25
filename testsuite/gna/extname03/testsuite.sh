#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS="--std=08 -frelaxed"
tests="extname02 extname03 extname04 extname05 extname06"
if "$GHDL" --version | grep -q "JIT code generator"; then
  #  Packages in the path of an external name.
  tests="extname01 $tests"
fi
for t in $tests; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    "$GHDL" --elab-run $GHDL_STD_FLAGS --interp $t
  fi
done

# No crash for incorrect names.
analyze_failure err1.vhdl 2>&1 | grep -q "cannot determine the type"
for t in err2 err3; do
  analyze $t.vhdl
  elab_simulate_failure $t 2>&1 | tee $t.log
  if grep -q "raised" $t.log; then exit 1; fi
  rm -f $t.log
done

clean

echo "Test successful"
