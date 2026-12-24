#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

synth ram_case.vhdl -e 2> ram_case.log > syn_ram_case.vhdl
test "$(grep -c "found RAM" ram_case.log)" -eq 3
rm -f ram_case.log

synth_tb ram_case

echo "Test successful"
