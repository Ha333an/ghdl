#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

for f in generic1 vunit1 bool1 zero1; do
  synth $f.vhdl -e $f > syn_$f.vhdl
  analyze syn_$f.vhdl
  clean
done

for f in err_generic1 err_generic2 err_generic3 err_zero1; do
  synth_failure $f.vhdl -e $f 2> $f.err
  #  Must be a proper error, not a crash.
  grep -q "$f.vhdl:.*:error:" $f.err
  if grep -q "GHDL Bug" $f.err; then
    echo "crash on $f"
    exit 1
  fi
done
rm -f *.err syn_*.vhdl

clean

echo "Test successful"
