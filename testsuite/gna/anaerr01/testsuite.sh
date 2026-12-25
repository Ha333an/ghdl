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

for t in conv1 aggr1 comp1 comp2 range1 indiv1 gpkg1 label1 attr1 const1 target1 aggr2 \
  label2 conf1 slice1 slice2 slice3 attr2 attr3 index1 \
  alias2 gpkg2 gsub1 acc1 wave1 vunit1 \
  spec1 aggr3 unit1 subt1 attr4 gsub2 psl1 \
  psl2 psl3 vunit2 gsub3 use1 wave2 \
  alias3 label3 gpkg3 indiv2 indiv3 mdimstr3 target2 \
  disc1 gensub1 use2 index2 read1; do
  echo "$t: errors expected"
  if "$GHDL" -a $GHDL_STD_FLAGS $t.vhdl > $t.log 2>&1; then
    echo "failure expected"
    exit 1
  fi
  check
done

t=alias4
if "$GHDL" -a $GHDL_STD_FLAGS -frelaxed $t.vhdl > $t.log 2>&1; then
  echo "failure expected"
  exit 1
fi
check

#  A new version of a unit with an error.
analyze replace1.vhdl
t=replace2
if "$GHDL" -a $GHDL_STD_FLAGS $t.vhdl > $t.log 2>&1; then
  echo "failure expected"
  exit 1
fi
if grep -q "circular" $t.log; then
  echo "incorrect error message"
  exit 1
fi
check

#  Base attribute of a constrained array type as prefix (was a crash).
analyze attrbase1.vhdl
elab_simulate attrbase1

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
