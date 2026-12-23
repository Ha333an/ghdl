#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

for f in param1 param2 countones1; do
  synth $f.vhdl -e $f > syn_$f.vhdl
  analyze syn_$f.vhdl
  clean
done

for f in err_param1 err_param2 err_countones1; do
  synth_failure $f.vhdl -e $f 2> $f.err
  #  Must be a proper error, not a crash.
  grep -q "$f.vhdl:.*:error:" $f.err
  if grep -q "GHDL Bug" $f.err; then
    echo "crash on $f"
    exit 1
  fi
done
rm -f *.err syn_*.vhdl

synth empty1.vhdl -e empty1 > syn_empty1.vhdl
analyze syn_empty1.vhdl
clean

#  Must be a proper error, not a crash.
synth_failure err_next_event1.vhdl -e err_next_event1 2> err.log
grep -q "err_next_event1.vhdl:12:.*:error:" err.log
rm -f err.log syn_empty1.vhdl

clean

echo "Test successful"
