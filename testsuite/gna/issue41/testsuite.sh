#! /bin/sh

. ../../testenv.sh

analyze repro.vhdl 2> repro.err
if [ "$(grep -c 'always calls itself' repro.err)" -ne 4 ]; then
    cat repro.err
    exit 1
fi
rm -f repro.err
elab_simulate repro

clean

echo "Test successful"
