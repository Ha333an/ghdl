#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

# Check the number of failures.
# Args: number command...
check ()
{
  exp=$1
  shift
  out=$("$@" 2>&1) || true
  echo "$out"
  if echo "$out" | grep -q "Bug occurred"; then
    echo "FAIL: crash"
    exit 1
  fi
  n=$(echo "$out" | grep -c "violation") || true
  if [ "$n" != "$exp" ]; then
    echo "FAIL: $n failures instead of $exp"
    exit 1
  fi
}

# Without a clock.
analyze unclocked1.vhdl
check 0 elab_simulate unclocked1 -gmax=5
# 4 directives fail for n = 6 and n = 7, and one only for n = 6
check 9 elab_simulate unclocked1 -gmax=7

analyze_failure err1.vhdl

# With a clock: bit conditions and failure of an assume directive.
analyze simul1.vhdl
check 1 elab_simulate simul1
if "$GHDL" --version | grep -q "JIT code generator"; then
  check 9 elab_simulate --interp unclocked1 -gmax=7
  check 1 elab_simulate --interp simul1
fi

clean

echo "Test successful"
