#! /bin/sh

. ../../testenv.sh

# PSL vunits in simulation.
export GHDL_STD_FLAGS=--std=08

# The vunits are added during elaboration, so this needs a JIT.
if ! "$GHDL" --version | grep -q "JIT code generator"; then
  echo "Test skipped (no JIT)"
  exit 0
fi

# Bound to an architecture; everything must hold, in all the modes.
analyze pkg.vhdl cnt.vhdl tb.vhdl cnt_ok.psl
for mode in --jit --elab-jit --interp; do
  "$GHDL" -r $mode $GHDL_STD_FLAGS tb --assert-level=error
done

elab_simulate tb --psl-report=ok.json
grep -q '"name": ".tb(behav).dut1@cnt(behav).cnt_ok.ovf1"' ok.json
grep -q '"name": ".tb(behav).dut2@cnt(behav).cnt_ok.bits(1).seen"' ok.json
grep -q '"file": "cnt_ok.psl"' ok.json
if grep -q '"status": "failed"\|"status": "not covered"' ok.json; then
  echo "FAIL: unexpected failure"
  exit 1
fi

# Another vunit, bound to the entity.  One assertion fails.
analyze cnt_ent.psl
for mode in --jit --elab-jit --interp; do
  "$GHDL" -r $mode $GHDL_STD_FLAGS tb > ent.log 2>&1
  grep -q "^cnt_ent.psl:5:12:@75ns:(psl assertion error): Assertion" ent.log
done
elab_simulate tb --psl-report=ent.json
test "$(grep -c '"status": "failed"' ent.json)" -eq 2
clean

# Instance and VHDL code in the vunit, bound to the architecture of an
# entity which has several architectures.
analyze helper.vhdl sub.vhdl top.vhdl v_a2.psl
for mode in --jit --elab-jit --interp; do
  "$GHDL" -r $mode $GHDL_STD_FLAGS top > a2.log 2>&1
  test "$(grep -c "^v_a2.psl:11:11:@55ns:.*cnt too large" a2.log)" -eq 2
done
clean

# Not bound, or bound to something which is not used.
analyze helper.vhdl sub.vhdl top.vhdl unused.vhdl v_none.psl
elab_simulate top --assert-level=error
clean

# Ambiguous: must be reported.
analyze helper.vhdl sub.vhdl top.vhdl err_ent.psl
if elab_simulate top; then
  echo "FAIL: error expected"
  exit 1
fi

rm -f ok.json ent.json ent.log a2.log
clean

echo "Test successful"
