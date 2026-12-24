#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze -Whide naming.vhdl 2> naming.err
if grep -q "hides" naming.err; then
  cat naming.err
  exit 1
fi
rm -f naming.err

clean

echo "Test successful"
