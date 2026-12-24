# Formal verification with this version of GHDL

This branch (`all-fixes`) is GHDL with additional PSL features and fixes. It is
not an official GHDL release: see <https://github.com/ghdl/ghdl> for that.

- [How it works](#how-it-works)
- [Installation](#installation)
- [First example](#first-example)
- [New PSL features](#new-psl-features)
- [New options](#new-options)
- [Limitations](#limitations)
- [Fixed issues](#fixed-issues)

## How it works

You describe what your design must do with PSL properties, written in the VHDL
file. They can be checked in two ways:

    VHDL + PSL --> GHDL --> Yosys plugin --> SBY --> solver    all possible inputs
    VHDL + PSL --> GHDL simulation                             inputs of your testbench

- **Formal verification**: GHDL converts the design and its properties to a
  netlist, and the plugin gives it to Yosys. SBY (SymbiYosys) then runs a solver,
  which searches for *any* input sequence that violates a property. If there is
  one, you get a waveform that shows it.
- **Simulation**: the same properties are checked while your testbench runs.

The kinds of directives:

| Directive | Meaning |
|---|---|
| `assert` | must always be true |
| `assume` | restricts the inputs considered by the solver |
| `cover`  | must be possible (find an example) |

The PSL features are in GHDL itself. The plugin is not modified, so use the
[official one](https://github.com/ghdl/ghdl-yosys-plugin).

## Installation

You need:

- a GNAT compiler (at least version 8), make, a C++ compiler and zlib
- a recent [Yosys](https://github.com/YosysHQ/yosys) and
  [SBY](https://github.com/YosysHQ/sby) (tested with Yosys 0.72; the current
  plugin doesn't work with old versions such as 0.47)
- a solver, such as Yices or Z3

Build and install GHDL:

```sh
git clone -b all-fixes https://github.com/Ha333an/ghdl.git
cd ghdl
mkdir build && cd build
../configure --prefix=/usr/local --enable-libghdl --enable-synth
make
sudo make install
sudo ldconfig
```

Then the plugin:

```sh
git clone https://github.com/ghdl/ghdl-yosys-plugin.git
cd ghdl-yosys-plugin
make
sudo make install
```

Rebuild the plugin each time you install another version of GHDL.

## First example

[`examples/formal`](examples/formal) contains a round robin arbiter for three
clients, with its properties.

```sh
cd examples/formal
sby --yosys "yosys -m ghdl" -f arbiter.sby
```

This runs three tasks:

| Task | Result |
|---|---|
| `prove` | the assertions are true for all the inputs |
| `cover` | finds how the three clients are served one after the other |
| `bug`   | a bug is inserted on purpose: `one_grant` must fail |

The waveform of the failure is in `arbiter_bug/engine_0/trace.vcd`.

The same properties in simulation:

```sh
ghdl -a --std=08 arbiter.vhdl tb_arbiter.vhdl
ghdl --elab-run --std=08 tb_arbiter --psl-report=psl.json --wave=arbiter.ghw --wave-psl
```

Add `-gbroken=true` after `tb_arbiter` to see the failures.

PSL is part of VHDL-2008. With older standards, write it in comments
(`-- psl assert ...`) and use the option `-fpsl`.

## New PSL features

The examples use `default clock is rising_edge (clk);`.

**Properties and sequences with parameters.** The parameters can be `boolean`,
`const`, `sequence` or `property`.

```vhdl
property handshake (boolean x, y; const k) is
  always (x -> next[k] (y));

a1 : assert handshake (req = '1', ack = '1', 2);
```

**`forall`** repeats a property for each value.

```vhdl
a2 : assert forall k in {0 to 2} :
  always (st (k) = '1' -> next (st (k + 1) = '1'));
```

**Numbers that depend on generics** (only for synthesis and formal
verification).

```vhdl
a3 : assert always (req = '1' -> next[latency] (ack = '1'));
```

**Directives without a clock**, when the property depends only on the current
values. There must be no default clock.

```vhdl
a4 : assert always (ack = d2);
```

**Functions.** `countones` and `isunknown` are new. `prev`, `stable`, `rose`,
`fell`, `onehot` and `onehot0` now also work in simulation.

```vhdl
a5 : assert always (onehot (st) and countones (st) = 1);
```

**Also:**

- `next!` and `next_event!` are accepted.
- Sequences with an empty part, like `{a; b[*0]; c}`, no longer crash.
- Vunits are also used by simulation, not only by synthesis.
- `restrict` is ignored in simulation instead of stopping it.

## New options

| Option | Effect |
|---|---|
| `--wave-psl` | adds the PSL directives to the GHW waveform (simulation) |
| `--assert-report=FILE` | writes a JSON report of the VHDL assertions (simulation) |
| `--assert-exit-level=LEVEL` | the exit status is 1 if an assertion of this level failed, without stopping the simulation |
| `--wave-start-time=TIME` | writes no waveform before this time (simulation) |
| `--keep-going` | for `ghdl -a`: analyzes all the files, even after an error |

The documentation of these options is in `doc/using`.

## Limitations

- Numbers that depend on generics are reported as an error in simulation.
- In simulation, vunits need the default (mcode) or the LLVM-JIT backend.
- In simulation, `prev` returns the value of an uninitialized signal (like
  `'U'`) until there are enough clock cycles.
- During synthesis, `isunknown` is true only for constants, as a net is always
  known.
- With the LLVM backend, the analysis of the example of issue #3567 (an entity
  with a generic subprogram) still crashes, as in the official version.

## Fixed issues

The numbers are those of <https://github.com/ghdl/ghdl/issues>.

- **PSL**: 245, 250, 1427, 1479, 1498, 1530, 2029, 2178, 2601, 2915
- **Synthesis**: 1542, 2022, 3324, 3414, 3418, 3564, 3565
- **Analysis and elaboration**: 1955, 2520, 2733, 3250, 3252, 3253, 3459, 3474,
  3567
- **Simulation and waveforms**: 1088, 1774, 2413, 2449, 2577, 2677, 2794, 2873,
  3004, 3276, 3320
- **VPI**: 1526, 2300, 3064
- **Other**: 3015

Each fix has a test in `testsuite`.
