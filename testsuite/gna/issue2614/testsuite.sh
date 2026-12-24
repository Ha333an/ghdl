#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

if ghdl_is_preelaboration; then
    analyze recursive_xor.vhdl recursive_xor_tb.vhdl
    elab_simulate recursive_xor_tb --fst=tb.fst

    if fstminer -h > /dev/null; then
	echo "Check with fstminer..."
	# The order of the signals within a time step doesn't matter.
	fstminer -d tb.fst -m 01 | grep xi | LC_ALL=C sort > miner.out
	diff_nocr miner.ref miner.out
    fi
    clean
fi


echo "Test successful"
