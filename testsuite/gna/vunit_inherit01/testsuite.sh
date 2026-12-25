#! /bin/sh

. ../../testenv.sh

#  Verification units are handled only by the JIT.
if "$GHDL" --version | grep -q "JIT code generator"; then
  GHDL_STD_FLAGS=--std=08
  analyze vu.vhdl
  elab_simulate vu > vu.out
  test $(grep -c "assertion error" vu.out) = 2
  grep -q "@35ns" vu.out
  grep -q "@45ns" vu.out

  rm -f vu.out
  clean
fi

echo "Test successful"
