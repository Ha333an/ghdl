#! /bin/sh

. ../../testenv.sh

# By default, stop at the first error and save nothing.
if "$GHDL" -a a.vhdl b.vhdl c.vhdl d.vhdl 2> err.txt; then
  echo "error expected"
  exit 1
fi
if grep -q "c.vhdl" err.txt; then
  cat err.txt
  exit 1
fi

if "$GHDL" -a --keep-going a.vhdl b.vhdl c.vhdl d.vhdl 2> err.txt; then
  echo "error expected"
  exit 1
fi
# All errors are reported.
grep -q "b.vhdl:2" err.txt
grep -q "c.vhdl:2" err.txt

# The correct units are in the library.
"$GHDL" --dir > dir.txt
grep -q "entity a$" dir.txt
if grep -q "entity b$" dir.txt || grep -q "entity c2$" dir.txt; then
  cat dir.txt
  exit 1
fi

if ghdl_is_preelaboration; then
  # With static elaboration the analysis is done for each unit.
  grep -q "entity c1$" dir.txt
  grep -q "entity c3$" dir.txt
  grep -q "architecture x of c1$" dir.txt
fi

# No error.
analyze --keep-going a.vhdl

rm -f err.txt dir.txt
clean

echo "Test successful"
