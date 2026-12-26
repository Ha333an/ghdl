#! /bin/sh

. ../../testenv.sh

synth retdir01.vhdl -e retdir01 > syn_retdir01.vhdl 2> retdir01.err
grep -q "retdir01.vhdl:19:5:.*direction of the returned value" retdir01.err
test "$(grep -c "warning:" retdir01.err)" -eq 1

rm -f syn_retdir01.vhdl retdir01.err

echo "Test successful"
