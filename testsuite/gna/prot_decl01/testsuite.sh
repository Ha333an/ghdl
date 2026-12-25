#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze prot_decl01.vhdl
elab_simulate prot_decl01
if "$GHDL" --version | grep -q "JIT code generator"; then
  elab_simulate --interp prot_decl01
fi

clean

echo "Test successful"
