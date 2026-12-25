#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=19

for f in view03 view03c; do
  analyze pkg.vhdl $f.vhdl tb_view03.vhdl
  elab_simulate tb_view03
  clean

  for o in "" "--keep-hierarchy=no"; do
    synth $o pkg.vhdl $f.vhdl -e view03 > syn_$f.vhdl
    analyze pkg.vhdl syn_$f.vhdl tb_view03.vhdl
    elab_simulate tb_view03 --ieee-asserts=disable-at-0
    clean
  done
done

echo "Test successful"
