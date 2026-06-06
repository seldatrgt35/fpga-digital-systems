# HDL Design Portfolio

This repository is a collection of digital logic components implemented in
VHDL and Verilog. It covers combinational circuits, finite-state machines,
iterative numerical hardware, reusable packages, and simulation semantics.

HDL projects use design units such as entities, architectures, packages, and
modules instead of object-oriented classes. Each design is separated from its
testbench and includes English comments plus self-checking assertions.

## Project Catalog

| Project | Language | Main concept |
| --- | --- | --- |
| `configurable-half-adder` | VHDL | Enable-controlled half adder |
| `four-bit-alu` | VHDL | Arithmetic, logic, and shift operations |
| `multi-input-mealy-fsm` | VHDL | Two-bit-input Mealy controller |
| `poisson-grid-solver` | VHDL | Structural Jacobi/Poisson iteration |
| `sr-latch` | VHDL | Level-sensitive SR storage element |
| `ripple-carry-adder` | VHDL | Hierarchical four-bit adder |
| `sequence-detector-fsm` | VHDL | Multi-symbol sequence detection |
| `parameterized-adder` | VHDL | Configurable-width unsigned adder |
| `average-pulse-unit` | VHDL | Package functions and timing procedures |
| `binary-mealy-fsm` | VHDL | Single-input Mealy controller |
| `mealy-fsm` | Verilog | Three-state Mealy controller |
| `delta-cycle-pipeline` | VHDL | Delta-cycle signal scheduling |

Additional design details are available in
[`docs/design-notes.md`](docs/design-notes.md).

## Requirements

- Python 3.10 or newer
- [GHDL](https://github.com/ghdl/ghdl) with VHDL-2008 support
- [Icarus Verilog](https://github.com/steveicarus/iverilog)

## Run All Tests

```bash
python scripts/run_all.py
```

Run one project:

```bash
python scripts/run_all.py --project four-bit-alu
```

List available project names:

```bash
python scripts/run_all.py --list
```

Compiled files and waveforms are written under `.build/`, which is excluded
from version control.

## Repository Layout

```text
.
|-- projects/
|   |-- vhdl/
|   |   `-- <project>/
|   |       |-- src/
|   |       `-- test/
|   `-- verilog/
|       `-- <project>/
|           |-- src/
|           `-- test/
|-- scripts/
|-- docs/
`-- .github/workflows/
```

## Notes

- Testbenches target simulation. Design files are synthesizable unless a source
  comment explicitly marks simulation-only behavior.
- VHDL projects use IEEE `numeric_std` for portable arithmetic.
- Every project is compiled in an isolated work directory to prevent design-unit
  name collisions between independent examples.
