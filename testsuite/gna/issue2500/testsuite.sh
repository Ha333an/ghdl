#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=-fpsl

# A number that depends on a generic is supported only for synthesis; there
# must be a clear error for simulation.
# The error is reported during elaboration with static elaboration, and during
# analysis otherwise.
if ghdl_is_preelaboration; then
  analyze ent.vhdl
  elab_simulate_failure ent -gREG_COUNT=3
else
  analyze_failure ent.vhdl
fi

clean

echo "Test successful"
