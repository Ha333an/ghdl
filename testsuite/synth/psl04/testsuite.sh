#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

for f in param3 forall1; do
  synth $f.vhdl -e $f > syn_$f.vhdl
  analyze syn_$f.vhdl
  clean
done

for f in err_forall1 err_forall2 err_forall3 err_param3; do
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
