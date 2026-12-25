#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08
analyze gsub_pkg.vhdl
for t in noparam noparam2 conc index field resol conv oper alias1 alias2 procz asgen asgen2 attr pname group1 overl loc caseg subt gen pall agg; do
  analyze $t.vhdl
  elab_simulate $t
  if "$GHDL" --version | grep -q "JIT code generator"; then
    elab_simulate --interp $t
  fi
done

clean

echo "Test successful"
