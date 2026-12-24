#! /bin/sh

. ../../testenv.sh

analyze repro.vhdl
elab repro

if ghdl_has_feature repro ghw; then
  # The times in the file must not depend on the time resolution.
  for res in fs ps; do
    simulate --time-resolution=$res repro --wave=repro-$res.ghw
    $GHWDUMP -s repro-$res.ghw | grep "^Time is" > repro-$res.txt
    grep "^Time is 3000000 fs" repro-$res.txt
    grep "^Time is 8000000 fs" repro-$res.txt
  done
  rm -f repro-*.ghw repro-*.txt
fi

if ghdl_has_feature repro ghw && ghdl_is_preelaboration; then
  # Both cannot be used at the same time, but there must be no crash.
  simulate_failure repro --wave=repro.ghw --fst=repro.fst 2>&1 | \
      tee repro.err
  grep "cannot be used together" repro.err
  rm -f repro.ghw repro.fst repro.err
fi

clean

echo "Test successful"
