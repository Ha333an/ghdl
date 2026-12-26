#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08
analyze psl_defclk02.vhdl vu.psl tb_psl_defclk02.vhdl

#  Verification units are handled only by the JIT.
if "$GHDL" --version | grep -q "JIT code generator"; then
  elab_simulate tb_psl_defclk02 > psl.out 2>&1

  #  One failure for each directive.
  for p in "vu.psl:2:3:@3ns" "psl_defclk02.vhdl:13:3:@3ns" "vu.psl:7:3:@7ns"
  do
    if [ "$(grep -c "$p" psl.out)" != 1 ]; then
      cat psl.out
      echo "missing failure at $p"
      exit 1
    fi
  done
  [ "$(grep -c "assertion error" psl.out)" = 3 ] || exit 1

  rm -f psl.out
fi

clean

echo "Test successful"
