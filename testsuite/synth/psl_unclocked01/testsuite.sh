#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS="--std=08"

"$GHDL" --synth --formal $GHDL_STD_FLAGS unclocked2.vhdl -e unclocked2 > syn_unclocked2.vhdl

# No registers, and all the directives are present.
if grep -q "rising_edge\|process" syn_unclocked2.vhdl; then
  echo "FAIL: registers"
  exit 1
fi
test $(grep -c -e "--  assert" syn_unclocked2.vhdl) -eq 3
test $(grep -c -e "--  assume" syn_unclocked2.vhdl) -eq 3
test $(grep -c -e "--  cover" syn_unclocked2.vhdl) -eq 1

rm -f syn_unclocked2.vhdl

echo "Test successful"
