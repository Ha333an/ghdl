#! /bin/sh

. ../../testenv.sh

# PSL functions countones and isunknown in simulation.
export GHDL_STD_FLAGS=--std=08

analyze func3.vhdl
elab_simulate func3 --assert-level=error

# Each of these assertions is wrong, and must fail.
sed '/^  ones1 :/,$d' func3.vhdl > wrong.head
while read -r expr; do
  {
    cat wrong.head
    echo "  wrong : assert always $expr;"
    echo "end behav;"
  } > wrong.vhdl
  analyze wrong.vhdl
  elab_simulate_failure func3 --assert-level=error
done <<EOF
countones (v) < 4
countones (bv) /= 7
not isunknown (v)
isunknown (v)
not isunknown (s)
EOF

rm -f wrong.head wrong.vhdl
clean

echo "Test successful"
