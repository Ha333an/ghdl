#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
GHDL_SYNTH_FLAGS=-fpsl

synth_analyze pslnever01

# All directives are present.
for l in c1 c2 c3 c4 r1 a1; do
  grep -q "^ *$l: .*assert" syn_pslnever01.vhdl
done

clean

echo "Test successful"
