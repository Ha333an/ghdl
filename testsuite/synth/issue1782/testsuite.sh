#! /bin/sh

. ../../testenv.sh

synth_tb imem 2> imem.err
if [ "$(grep -c 'found RAM .*width: 8 bits, depth: 16' imem.err)" -ne 4 ]; then
    cat imem.err
    echo "RAMs not found"
    exit 1
fi
rm -f imem.err

echo "Test successful"
