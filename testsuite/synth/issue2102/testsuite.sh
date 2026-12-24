#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

analyze ram_slice.vhdl tb_ram_slice.vhdl
elab_simulate tb_ram_slice
clean

synth ram_slice.vhdl -e 2> ram_slice.log > syn_ram_slice.vhdl
test "$(grep -c "found RAM" ram_slice.log)" -eq 2
rm -f ram_slice.log

analyze syn_ram_slice.vhdl tb_ram_slice.vhdl
elab_simulate tb_ram_slice
clean

echo "Test successful"
