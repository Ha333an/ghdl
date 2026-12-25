#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS="--std=08 -fpsl"
analyze pslcomment01.vhdl 2> pslcomment01.err
grep ":7:.*PSL in a block comment is ignored" pslcomment01.err
if [ "$(grep -c "warning:" pslcomment01.err)" -ne 1 ]; then
  echo "one warning expected"
  exit 1
fi

export GHDL_STD_FLAGS=--std=08
analyze pslcomment01.vhdl 2> pslcomment01.err
if [ -s pslcomment01.err ]; then
  echo "unexpected warning"
  exit 1
fi

rm -f pslcomment01.err
clean

echo "Test successful"
