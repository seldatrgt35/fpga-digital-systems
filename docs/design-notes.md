# Design Notes

## Combinational Logic

- `configurable-half-adder` adds an enable input to the standard half-adder
  truth table.
- `four-bit-alu` implements subtraction, addition, increment, decrement,
  bitwise operations, and arithmetic shifts with carry and overflow flags.
- `ripple-carry-adder` builds a four-bit adder hierarchically from half-adder
  and full-adder components.
- `parameterized-adder` uses a generic width and `numeric_std` arithmetic.

## Sequential Logic

- `sr-latch` models set, reset, hold, and invalid input conditions.
- `sequence-detector-fsm` recognizes the input sequence `11 -> 10 -> 00`.
- `multi-input-mealy-fsm`, `binary-mealy-fsm`, and `mealy-fsm` demonstrate
  different Mealy state-transition tables in VHDL and Verilog.

## Structural and Numerical Design

- `poisson-grid-solver` contains twelve interconnected cells that perform
  synchronous Jacobi iterations over a three-by-four grid.
- Boundary values are constants, while all interior values update together on
  each rising clock edge.

## Simulation Semantics

- `average-pulse-unit` demonstrates reusable package functions and a procedure
  containing timing controls. Its pulse generator is intentionally
  simulation-only.
- `delta-cycle-pipeline` demonstrates how chained signal assignments settle
  across multiple VHDL delta cycles without advancing simulation time.

## Verification

Every project includes a self-checking testbench. Assertions validate outputs,
state transitions, arithmetic flags, iteration values, or delta-cycle timing.
The top-level test runner keeps each project in an isolated simulator work
directory and stops immediately when a check fails.
