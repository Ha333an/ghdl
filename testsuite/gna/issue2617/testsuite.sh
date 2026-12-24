#! /bin/sh

. ../../testenv.sh

analyze repro.vhdl
elab repro

# Signals are not available on windows.
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) has_kill=false;;
    *) has_kill=true;;
esac

if $has_kill && ghdl_has_feature repro vcd; then
    # Do not use the simulate function, to get the pid.
    # The simulation never stops by itself.  Limit the cpu time (the limit is
    # inherited) so that it cannot run forever in case of failure.
    (
        ulimit -t 60
        exec "$GHDL" -r $GHDL_STD_FLAGS $GHDL_FLAGS repro --vcd=repro.vcd
    ) > repro.out &
    pid=$!

    # Wait until the simulation is started.
    n=0
    while [ ! -s repro.vcd ] && [ $n -lt 30 ]; do
        sleep 1
        n=$((n + 1))
    done

    # Only the ghdl process receives the signal, but the simulation has to stop.
    kill -TERM $pid
    if wait $pid; then
        echo "failure expected"
        exit 1
    fi
    grep "simulation interrupted @" repro.out

    # The last line must be complete.
    tail -n 1 repro.vcd | grep -E '^(#[0-9]+|[01].)$'
    test "$(tail -c 1 repro.vcd | wc -l)" -eq 1
    rm -f repro.vcd repro.out
fi

clean

echo "Test successful"
