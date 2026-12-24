#! /bin/sh

. ../../testenv.sh

# --work= between files.
if ghdl_is_preelaboration; then
  "$GHDL" -s --work=lib1 pkg.vhdl --work=lib2 ent.vhdl top.vhdl
fi

analyze --work=lib1 pkg.vhdl --work=lib2 ent.vhdl
analyze --work=lib2 top.vhdl
elab_simulate --work=lib2 top
clean lib1
clean lib2

analyze --keep-going --work=lib1 pkg.vhdl --work=lib2 ent.vhdl top.vhdl
elab_simulate --work=lib2 top
clean lib1
clean lib2

echo "Test successful"
