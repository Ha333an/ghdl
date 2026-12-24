#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze -Wsensitivity call.vhdl 2> call.log
grep -q "call.vhdl:34:12:warning: .*signal \"inp\" read by procedure \"copy_inp\"" call.log
grep -q "call.vhdl:34:12:warning: .*signal \"inp2\" read by" call.log
test "$(grep -c "warning:" call.log)" -eq 2

rm -f call.log
clean

echo "Test successful"
