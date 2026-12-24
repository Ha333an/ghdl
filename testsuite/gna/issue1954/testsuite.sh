#! /bin/sh

. ../../testenv.sh

analyze repro.vhdl
elab repro

if simulate repro --help | grep -q disp-tree; then
    simulate repro -gg=7 --disp-tree > repro.out
    diff --strip-trailing-cr repro.ref repro.out
    rm -f repro.out
fi

clean

echo "Test successful"
