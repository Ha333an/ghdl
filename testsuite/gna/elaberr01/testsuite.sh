#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze recurs01.vhdl recurs02.vhdl aggr01.vhdl genrng01.vhdl index2.vhdl
elab_simulate recurs02
if "$GHDL" --version | grep -q "JIT code generator"; then
  elab_simulate --interp recurs02
  for t in recurs01 aggr01 genrng01 index2; do
    for m in "" --interp; do
      echo "Elaboration failure expected for $t $m"
      if "$GHDL" --elab-run $GHDL_STD_FLAGS $m $t > $t.log 2>&1; then
        echo "failure expected"
        exit 1
      fi
      cat $t.log
      if grep -q "Bug occurred\|raised" $t.log || ! grep -q "error:" $t.log; then
        exit 1
      fi
      rm $t.log
    done
  done
fi

clean

echo "Test successful"
