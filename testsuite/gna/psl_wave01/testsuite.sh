#! /bin/sh

. ../../testenv.sh

# PSL directives in the GHW file.
export GHDL_STD_FLAGS=--std=08

analyze repro.vhdl
elab_simulate repro --wave=repro.ghw --wave-psl

ghw_dump repro
grep -q "signal odd: psl_count: #1" repro.txt
grep -q "signal three: psl_count: #2" repro.txt

# Values of the two directives when they change.
"$GHWDUMP" -s repro.ghw | awk '
  /^Time is/ { t = $3 / 1000000 }
  /^#1:/ && $2 != a { a = $2; printf "odd %s @%d\n", a, t }
  /^#2:/ && $2 != b { b = $2; printf "three %s @%d\n", b, t }' > repro.out
cat > repro.ref <<EOF
odd 1 @25
three 1 @35
odd 2 @45
EOF
diff_nocr repro.ref repro.out

# Not present by default.
elab_simulate repro --wave=repro.ghw
if "$GHWDUMP" -h repro.ghw | grep psl_count; then
  echo "FAIL: unexpected psl signals"
  exit 1
fi

rm -f repro.ghw repro.txt repro.out repro.ref
clean

echo "Test successful"
