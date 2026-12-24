#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze ws.vhdl
elab ws

# Check the VCD timestamps of file $1: first is $2, last is $3.
check_vcd ()
{
  first=$(grep '^#' $1 | head -n 1)
  last=$(grep '^#' $1 | tail -n 1)
  if [ "$first" != "#$2" ] || [ "$last" != "#$3" ]; then
    cat $1
    echo "bad times"
    exit 1
  fi
}

# Issue #2794: last time step, with its changes.
if ghdl_has_feature ws ghw; then
  simulate ws --wave=ws.ghw
  "${GHWDUMP:-ghwdump}" -s ws.ghw > ws.txt
  grep -q "Time is 47000000 fs" ws.txt
  tail -n 1 ws.txt | grep -q ": 13"
fi

if ghdl_has_feature ws vcd; then
  simulate ws --vcd=ws.vcd
  check_vcd ws.vcd 0 47000000
  tail -n 1 ws.vcd | grep -q "b1101 "
fi

# Issue #3276: start time.  There is no event at 22 ns.
if ghdl_has_feature ws ghw; then
  simulate ws --wave=ws.ghw --wave-start-time=22ns
  "${GHWDUMP:-ghwdump}" -s ws.ghw > ws.txt
  head -n 1 ws.txt | grep -q "Time is 22000000 fs"
  # Last value of the first snapshot (12 lines).
  head -n 11 ws.txt | tail -n 1 | grep -q ": 9"
fi

if ghdl_has_feature ws vcd; then
  simulate ws --vcd=ws.vcd --wave-start-time=22ns
  check_vcd ws.vcd 22000000 47000000
fi

if ghdl_has_feature ws fst; then
  simulate ws --fst=ws.fst --wave-start-time=22ns
fi

# Never started.
if ghdl_has_feature ws ghw; then
  simulate ws --wave=ws.ghw --wave-start-time=100ns
fi

rm -f ws.ghw ws.vcd ws.fst ws.txt
clean

echo "Test successful"
