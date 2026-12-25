#! /bin/sh

. ../../testenv.sh

# The output of reprint must be valid, and fmt must not change the tokens.
export GHDL_STD_FLAGS=--std=08

for t in psl1 psl2 decl1; do
  analyze $t.vhdl
  clean

  "$GHDL" --reprint $GHDL_STD_FLAGS $t.vhdl > $t.rep
  analyze $t.rep
  clean

  # Without analysis.
  "$GHDL" --reprint --no-sem $GHDL_STD_FLAGS $t.vhdl > $t.rep
  analyze $t.rep
  clean

  "$GHDL" fmt $GHDL_STD_FLAGS $t.vhdl > $t.fmt
  diff -bB $t.vhdl $t.fmt
  "$GHDL" fmt --level=space $GHDL_STD_FLAGS $t.vhdl > $t.fmt
  analyze $t.fmt
  clean

  rm -f $t.rep $t.fmt
done

echo "Test successful"
