#! /bin/sh

. ../../testenv.sh

synth_tb ways 2> ways.err
if [ "$(grep -c 'found RAM .*width: 8 bits, depth: 4' ways.err)" -ne 3 ]; then
    cat ways.err
    echo "RAMs not found"
    exit 1
fi
rm -f ways.err

echo "Test successful"
