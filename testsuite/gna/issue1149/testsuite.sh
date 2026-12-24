#! /bin/sh

. ../../testenv.sh

# Usage: check "PATHS" "SIGNALS"
# Check SIGNALS are dumped when PATHS are in the option file.
check ()
{
  # No filename expansion in the paths.
  set -f
  { echo '$ version 1.1'; printf "%s\n" $1; } > filter.opt
  set +f
  simulate top --vcd=out.vcd --read-wave-opt=filter.opt 2> warn.log
  if grep -q warning warn.log; then
    cat warn.log
    exit 1
  fi
  # Display the full name of the signals.
  awk '$1 == "$scope" { n++; s[n] = $3 }
       $1 == "$upscope" { n-- }
       $1 == "$var" { sub(/\[.*/, "", $5); p = "";
                      for (i = 1; i <= n; i++) p = p s[i] "/";
                      print p $5 }' out.vcd | sort > out.txt
  printf "%s\n" $2 | sort > ref.txt
  diff ref.txt out.txt
}

analyze top.vhdl
elab top

if ghdl_has_feature top vcd; then
  # Only excluded signals.
  check "!/top/big !/top/*/mem" "pkg/psig1 pkg/psig2 top/clk
    top/u1/clk top/u1/cnt top/u1/inner/deep
    top/u2/clk top/u2/cnt top/u2/inner/deep"

  # Excluded signals of a package, and a scope.
  check "!pkg.psig2 !/top/u1 !/top/**/mem" "pkg/psig1 top/clk top/big
    top/u2/clk top/u2/cnt top/u2/inner/deep"

  # Added and removed signals (/top/**/clk is for the sub entities).
  check "/top/** !/top/**/clk !/top/u2/**" "top/big top/clk
    top/u1/mem top/u1/cnt top/u1/inner/deep"

  # The last path is used.
  check "/top/u1/* !/top/u1/* /top/u1/cnt" "top/u1/cnt"
  check "/top/** !/top/** /top/u2/inner/deep" "top/u2/inner/deep"
  check "/top/clk !/top/clk /top/clk" "top/clk"
  check "!/top/clk /top/*" "top/clk top/big"

  # With ghw.
  printf "%s\n" '$ version 1.1' "!/top/big" "!/top/**/mem" "!/top/clk" > filter.opt
  simulate top --wave=out.ghw --read-wave-opt=filter.opt
  test -s out.ghw

  # Errors.
  for p in "!" "!/" "!/top/"; do
    echo "$p" > filter.opt
    if simulate top --vcd=out.vcd --read-wave-opt=filter.opt; then
      echo "error expected for path '$p'"
      exit 1
    fi
  done

  rm -f out.vcd out.ghw out.txt ref.txt filter.opt warn.log
fi

clean

echo "Test successful"
