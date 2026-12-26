#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze ieeeassert01.vhdl
elab ieeeassert01

#  Check the number of messages from: the ieee library, the function and the
#  process.
check ()
{
    n1=$(grep -c "metavalue detected" ieeeassert01.out || true)
    n2=$(grep -c "user function$" ieeeassert01.out || true)
    n3=$(grep -c "user process$" ieeeassert01.out || true)
    if [ "$n1 $n2 $n3" != "$1" ]; then
        cat ieeeassert01.out
        echo "got: $n1 $n2 $n3, expected: $1"
        exit 1
    fi
}

run_opts ()
{
    simulate "$@" ieeeassert01 --ieee-asserts=enable > ieeeassert01.out 2>&1
    check "6 2 2"
    simulate "$@" ieeeassert01 --ieee-asserts=disable-at-0 \
        > ieeeassert01.out 2>&1
    check "3 2 2"
    simulate "$@" ieeeassert01 --ieee-asserts=disable > ieeeassert01.out 2>&1
    check "0 2 2"
    simulate "$@" ieeeassert01 --asserts=disable-at-0 > ieeeassert01.out 2>&1
    check "3 1 1"
    simulate "$@" ieeeassert01 --asserts=disable > ieeeassert01.out 2>&1
    check "0 0 0"
}

simulate ()
{
    "$GHDL" --elab-run $GHDL_STD_FLAGS "$@"
}

run_opts
#  The interpreter exists only with the JIT backends.
if "$GHDL" --version | grep -q "JIT code generator"; then
    run_opts --interp
fi

rm -f ieeeassert01.out
clean

echo "Test successful"
