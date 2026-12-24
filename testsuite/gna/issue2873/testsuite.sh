#! /bin/sh

. ../../testenv.sh

analyze ent.vhdl
elab ent

# No failure by default.
simulate ent
simulate ent --assert-exit-level=failure
simulate_failure ent --assert-exit-level=error
simulate_failure ent --assert-exit-level=note

clean

# Also for PSL assertions.
export GHDL_STD_FLAGS=--std=08
analyze psl1.vhdl
elab psl1
simulate psl1
simulate_failure psl1 --assert-exit-level=error

clean

echo "Test successful"
