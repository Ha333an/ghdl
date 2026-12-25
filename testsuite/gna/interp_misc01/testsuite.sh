#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
if ! "$GHDL" --version | grep -q "JIT code generator"; then
  echo "Test skipped (no JIT)"
  exit 0
fi

for t in im01 im02; do
  analyze $t.vhdl
  elab_simulate $t
  elab_simulate --interp $t
done

#  Run-time errors.
analyze im03.vhdl
for g in 1 2 3; do
  if "$GHDL" -r --interp $GHDL_STD_FLAGS im03 -gg=$g > im03.log 2>&1; then
    echo "failure expected"
    exit 1
  fi
  grep -q "error:" im03.log
  if grep -q "raised" im03.log; then
    cat im03.log
    exit 1
  fi
done

rm -f im03.log
clean

echo "Test successful"
