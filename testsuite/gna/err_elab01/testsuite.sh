#! /bin/sh

. ../../testenv.sh

analyze err_elab01.vhdl
if elab_simulate err_elab01 > err_elab01.out 2>&1; then
  echo "failure expected"
  exit 1
fi
cat err_elab01.out
if grep "Bug occurred" err_elab01.out; then
  exit 1
fi

clean
rm -f err_elab01.out

echo "Test successful"
