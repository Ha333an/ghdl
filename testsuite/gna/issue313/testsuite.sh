#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze_failure ops.vhdl 2> ops.log
grep -q "(type of the operand is t)" ops.log
grep -q "(types of the operands are a subtype of bit_vector and universal_integer)" ops.log
grep -q "(types of the operands are t and integer)" ops.log
grep -q "(types of the operands are integer and universal_real)" ops.log

rm -f ops.log
clean

echo "Test successful"
