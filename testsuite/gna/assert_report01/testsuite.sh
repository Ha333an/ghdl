#! /bin/sh

. ../../testenv.sh

# Report of the VHDL assertions.
export GHDL_STD_FLAGS=--std=08

check ()
{
  # NAME LINE COUNT: check there is an entry for them.
  if ! tr -d '\n' < repro.json | sed 's/}, *{/}\n{/g' \
      | grep -F "\"name\": \".repro(behav)$1\"" \
      | grep "\"line\": $2, *\"failure-count\": $3,"; then
    echo "FAIL: no entry for $1 line $2, count $3"
    exit 1
  fi
}

analyze repro.vhdl
elab_simulate repro --assert-report=repro.json

check ".g(1).dut@sub(behav).conc" 13 7
check ".g(2).dut@sub(behav).conc" 13 3
check ".g(1).dut@sub(behav).P0" 18 0
check ".g(1).dut@sub(behav).P0.lab" 19 1
check ".g(2).dut@sub(behav).P0" 20 1
check ".g(2).dut@sub(behav).P0" 9 1
check ".final" 40 0
grep -q '"assert": 11,' repro.json
grep -q '"assert-failure": 8,' repro.json
grep -q '"assert-pass": 3' repro.json

# Also written if the simulation is stopped by an assertion.
elab_simulate_failure repro --assert-report=repro.json --assert-level=error
check ".g(1).dut@sub(behav).P0" 20 1

rm -f repro.json
clean

echo "Test successful"
