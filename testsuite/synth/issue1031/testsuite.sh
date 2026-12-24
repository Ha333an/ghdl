#! /bin/sh

. ../../testenv.sh

synth_failure arr.vhdl -e 2> arr.log
grep "s1(0)$" arr.log
grep "s2(2)(4 downto 1)$" arr.log
grep "s3.v(2 downto 1)$" arr.log

rm -f arr.log

echo "Test successful"
