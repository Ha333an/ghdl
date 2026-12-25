#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
#  An error is expected, not a crash.
check ()
{
  cat $t.log
  if grep -q "Bug occurred\|raised" $t.log || ! grep -q "error:" $t.log; then
    echo "$t: failure"
    exit 1
  fi
  rm $t.log
}

for t in conv1 aggr1 comp1 comp2 range1 indiv1 gpkg1 label1 attr1 const1 target1 aggr2; do
  echo "$t: errors expected"
  if "$GHDL" -a $GHDL_STD_FLAGS $t.vhdl > $t.log 2>&1; then
    echo "failure expected"
    exit 1
  fi
  check
done

if "$GHDL" --version | grep -q "JIT code generator"; then
  t=alias1
  analyze $t.vhdl
  for m in "" --interp; do
    if "$GHDL" --elab-run $GHDL_STD_FLAGS $m $t > $t.log 2>&1; then
      echo "failure expected"
      exit 1
    fi
    check
  done
fi

clean

echo "Test successful"
