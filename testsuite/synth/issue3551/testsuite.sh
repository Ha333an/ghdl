#! /bin/sh

. ../../testenv.sh

GHDL_STD_FLAGS=--std=08

# Check that there are NUM lines with LAYOUT in the netlist FILE.
check_layout ()
{
    if [ "$(grep -cF "ghdl_layout$3" $1)" -ne $2 ]; then
        cat $1
        echo "expect $2 times $3"
        exit 1
    fi
}

synth --out=raw lay.vhdl -e lay > lay.raw
check_layout lay.raw 0 ""

# No attribute for the memory.
synth --emit-layout --out=raw lay.vhdl -e lay > lay.raw
check_layout lay.raw 2 ""
check_layout lay.raw 1 '="{st:0=2;n:2=4;els:6=[2:4]{a:0=4;\B;=1\:4=1};m:21=[0:1][3:2]2}"'
check_layout lay.raw 1 '="{a:0=4;\B;=1\:4=1}"'

# The attribute must be accepted in the outputs.
synth --emit-layout lay.vhdl -e lay > syn_lay.vhdl
check_layout syn_lay.vhdl 2 " of "
analyze syn_lay.vhdl

synth --emit-layout --out=raw ports.vhdl -e ports > ports.raw
#  Both for the top entity and for the sub-entity.
check_layout ports.raw 2 ' of \i.y := "[0:1]{a:0=4;v:4=1}"'
check_layout ports.raw 2 ' of \o.y := "[0:1]{a:0=4;v:4=1}"'
#  Generic type.
if ! grep -F '\ts:' ports.raw | grep -qF '"{a:0=4;v:4=1}"'; then
    cat ports.raw
    exit 1
fi

synth --emit-layout ports.vhdl -e ports > syn_ports.vhdl
#  Generic types are not supported by the other back-ends.
if "$GHDL" --version | grep -q "JIT code generator"; then
    analyze ports.vhdl syn_ports.vhdl
fi

clean

#  Ports with a mode view are skipped.
GHDL_STD_FLAGS=--std=19
synth --emit-layout --out=raw views.vhdl -e views > views.raw
check_layout views.raw 2 ""
check_layout views.raw 1 ' of \i := "[0:1]{a:0=4;v:4=1}"'
check_layout views.raw 1 ' of \o := "[0:1]{a:0=4;v:4=1}"'

rm -f views.raw lay.raw ports.raw syn_lay.vhdl syn_ports.vhdl
clean

echo "Test successful"
