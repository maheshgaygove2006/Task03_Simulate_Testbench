# Task 03: Simulate testbench (VLSI Design Internship)

All data is synthetic practice data.

## Files
- `tb/tb_controller.v`: self-checking testbench (main deliverable)
- `rtl/controller.v`: design under test, carried over from Task 02
- `run.py`: runs all tests and writes `output/validation-results.csv`

## Workflow (original to output)
1. Originals are kept unchanged in `input/`.
2. The testbench reads the CSV, drives inputs on the falling clock edge and compares `y` just after the rising edge.
3. It then checks that reset acts only on a rising edge.
4. Logs go to `evidence/`, the waveform to `output/waveform.vcd`.

## Changes from Task 02
- Missing and invalid fields are now rejected inside the testbench (previously by a Python script).
- Input file can be chosen with `+FILE=`, and `+VCD` records a waveform.
- Added a wrong-expected-value test to show that mismatches are detected. A reported FAIL in that log is intended.

## Setup and run
Python 3 and Icarus Verilog (tested with Icarus 12.0 on Linux).

    python run.py
    gtkwave output/waveform.vcd

## Assumptions and limitations
- Registered output, synchronous active-high reset that overrides enable.
- The 10 ns clock is for simulation only.
- The header line is skipped, not checked; lines must be shorter than 128 characters.
- Functional simulation only: no timing analysis or hardware test.

Files in `tests/` are synthetic.
