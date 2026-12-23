#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=-fpsl

# A number that depends on a generic is supported only for synthesis; there
# must be a clear error for simulation.
analyze ent.vhdl
elab_simulate_failure ent -gREG_COUNT=3

clean

echo "Test successful"
