# SystemVerilog zero counters

A digital design and timing study of combinational circuits that count the zero bits in 3-, 7-, and 15-bit input words. I developed these circuits for Digital Logic Design coursework at the University of Tehran.

## Design

| Width | Implementation |
| --- | --- |
| 3 bits | [Transistor-level MOS networks](rtl/zc_3_input_transistor.sv), [NAND/NOR gates](rtl/zc_3_input_gate.sv), and [Boolean expressions](rtl/zc_3_input_expr.sv) |
| 7 bits | [Transistor and expression variants](rtl/zc_7_input.sv) that combine two groups of three bits and one remaining bit |
| 15 bits | [Hierarchical transistor model](rtl/zc_15_input.sv) that combines two 7-bit groups and one remaining bit |

A three-input zero counter also works as a one-bit full adder when its three inputs are inverted. The wider counters reuse that property to add group counts and carry bits.

## Reproduce the simulations

Install GNU Make and Icarus Verilog.

```sh
make test
make timing
```

`make test` checks all 8, 128, and 32,768 possible input words for the 3-, 7-, and 15-input counters against a reference zero count. `make timing` drives all 24 directed single-bit transitions of the 3-input counter and writes `build/timing.vcd` for waveform inspection.

| Three-input model | Longest simulated settling time |
| --- | ---: |
| Transistor | 26 ns |
| Gate | 29 ns |
| Expression | 47 ns |

Settling time is measured from the input transition to the final change of either output bit. These values come from the specified Verilog primitive and expression delays in Icarus Verilog 13.0. They describe the behavior of the simulation models.

## Coursework files

[Submitted report](coursework/submitted-report.pdf) covering the transistor-level, gate-level, and expression-based implementations.
