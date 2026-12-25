#! /bin/sh

. ../../testenv.sh

# A file larger than the usual stack (8MB).
{
  echo "entity large is"
  echo "end large;"
  echo "architecture behav of large is"
  echo "begin"
  awk 'BEGIN {
    s = "--";
    while (length (s) < 100) s = s " comment";
    for (i = 0; i < 120000; i++) print s;
  }'
  echo "  assert false report \"end of large file\" severity note;"
  echo "end behav;"
} > large.vhdl

analyze large.vhdl
elab_simulate large

clean
rm -f large.vhdl

echo "Test successful"
