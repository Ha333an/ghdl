#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
for t in shift01 shift02; do
    synth_tb $t
    GHDL_SYNTH_FLAGS=--out=vhdl-ieee synth_tb $t
done

#  Rotations of a vector whose length is a power of 2.
synth -glen=8 shift01.vhdl -e shift01 > syn_shift01.vhdl
analyze syn_shift01.vhdl tb_shift01.vhdl
elab_simulate tb_shift01 -glen=8
clean
rm -f syn_*.vhdl

echo "Test successful"
