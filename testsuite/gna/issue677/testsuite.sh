#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze_failure repro.vhdl 2> repro.err
# One for the assignment, one for the association.
if [ "$(grep -c 'type of "s4" is declared in .*"pkg4", .* in .*"pkg8"' repro.err)" -ne 2 ]; then
    cat repro.err
    exit 1
fi
rm -f repro.err

clean

echo "Test successful"
