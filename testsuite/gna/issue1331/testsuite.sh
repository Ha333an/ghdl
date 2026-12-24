#! /bin/sh

. ../../testenv.sh

export GHDL_STD_FLAGS=--std=08

analyze wctrl.vhdl
elab wctrl

# Check that the times (in ns) dumped in file wctrl.txt are $1.
check_times ()
{
  res=$(echo $(cat wctrl.txt))
  if [ "$res" != "$1" ]; then
    echo "got:      $res"
    echo "expected: $1"
    exit 1
  fi
}

# Without wave file, the calls are ignored.
simulate wctrl

# Dumped until 10 ns (excluded), from 20 ns until 30 ns (excluded) and from
# 40 ns.
on0="0 1 2 3 4 5 6 7 8 9"
on1="20 21 22 23 24 25 26 27 28 29"
on2="40 41 42 43 44 45 46 47 48 49 50"

vcd_times ()
{
  sed -n -e 's/^#\([0-9]*\)000000$/\1/p' -e 's/^#0$/0/p' wctrl.vcd > wctrl.txt
}

if ghdl_has_feature wctrl vcd; then
  simulate wctrl --vcd=wctrl.vcd
  vcd_times
  check_times "$on0 10 $on1 30 $on2"
  [ $(grep -c '^\$dumpoff' wctrl.vcd) = 2 ]
  [ $(grep -c '^\$dumpon' wctrl.vcd) = 2 ]
  # The values are unknown when suspended.  All of them (including the signal
  # that changed in between) are written on resume.
  sed -n '/^#10000000$/,/^\$end/p' wctrl.vcd | grep -q '^bx '
  sed -n '/^#20000000$/,/^\$end/p' wctrl.vcd > wctrl.txt
  grep -q '^b00010100 ' wctrl.txt
  id=$(sed -n 's/^\$var .* \([^ ]*\) once \$end/\1/p' wctrl.vcd)
  fgrep -q "1$id" wctrl.txt

  # Suspended since the beginning.
  simulate wctrl -ginit_stop=true --vcd=wctrl.vcd
  vcd_times
  check_times "$on1 30 $on2"

  # With --wave-start-time.
  simulate wctrl --vcd=wctrl.vcd --wave-start-time=5ns
  vcd_times
  check_times "5 6 7 8 9 10 $on1 30 $on2"
  simulate wctrl --vcd=wctrl.vcd --wave-start-time=15ns
  vcd_times
  check_times "$on1 30 $on2"
  simulate wctrl --vcd=wctrl.vcd --wave-start-time=45ns
  vcd_times
  check_times "45 46 47 48 49 50"
fi

ghw_times ()
{
  "${GHWDUMP:-ghwdump}" -s wctrl.ghw > wctrl.out
  # Time 0 may appear twice: snapshot and first cycle.
  sed -n -e 's/^Time is \([0-9]*\)000000 fs.*/\1/p' -e 's/^Time is 0 fs.*/0/p' \
    wctrl.out | uniq > wctrl.txt
}

if ghdl_has_feature wctrl ghw; then
  simulate wctrl --wave=wctrl.ghw
  ghw_times
  check_times "$on0 $on1 $on2"
  # On resume, value of 'once' (the last signal).
  sed -n '/^Time is 9000000 fs/,/^Time is 20000000/p' wctrl.out \
    | grep -v '^Time' | tail -n 1 | grep -q "'0'"
  sed -n '/^Time is 20000000 fs/,/^Time is 21000000/p' wctrl.out \
    | grep -v '^Time' | tail -n 1 | grep -q "'1'"

  simulate wctrl -ginit_stop=true --wave=wctrl.ghw
  ghw_times
  check_times "0 $on1 $on2"

  simulate wctrl --wave=wctrl.ghw --wave-start-time=15ns
  ghw_times
  check_times "$on1 $on2"
fi

if ghdl_has_feature wctrl fst; then
  simulate wctrl --fst=wctrl.fst
  simulate wctrl -ginit_stop=true --fst=wctrl.fst
fi

rm -f wctrl.vcd wctrl.ghw wctrl.fst wctrl.txt wctrl.out
clean

echo "Test successful"
