#! /bin/sh

. ../../testenv.sh

# PSL parameters and forall in simulation.
export GHDL_STD_FLAGS="--std=08 -fpsl"

for t in param1 param2 param3; do
  analyze $t.vhdl
done

elab_simulate param1 --assert-level=error --psl-report=param1.json
if grep -q '"status": "failed"\|"status": "not covered"' param1.json; then
  echo "FAIL: unexpected failure"
  exit 1
fi

# Wrong assertions.
for t in param2 param3; do
  elab_simulate_failure $t --assert-level=error
done

rm -f param1.json
clean

echo "Test successful"
