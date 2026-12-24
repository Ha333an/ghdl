#! /bin/sh

. ../../testenv.sh

backend=$("$GHDL" version backend)
case "$backend" in
    mcode|llvm|llvm-jit|gcc|interpretation) ;;
    *) echo "unexpected backend: $backend"; exit 1;;
esac

if "$GHDL" version unknown 2> /dev/null; then
    echo "error expected"
    exit 1
fi

echo "Test successful"
