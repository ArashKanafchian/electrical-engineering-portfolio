# 16-bit SystemVerilog arithmetic logic unit

Behavioral and structural implementations of an eight-operation, signed 16-bit ALU. I developed both designs for Digital Logic Design coursework at the University of Tehran.

## Operations

| `opc` | Output |
| --- | --- |
| `000` | `M + N + carry_in` |
| `001` | `M + N / 3` |
| `010` | `M + 1` |
| `011` | `3 × M` |
| `100` | `M AND N` |
| `101` | `M OR N` |
| `110` | `NOT M` |
| `111` | `M` |

Arithmetic outputs wrap to 16 bits. The [behavioral ALU](rtl/alu_behavioral.sv) uses signed division with truncation toward zero. The [structural ALU](rtl/alu_structural.sv) uses a shared arithmetic adder, operand multiplexers, and a shift-add tree for the division opcode. That tree sums `N >>> 2`, `N >>> 4`, `N >>> 6`, and `N >>> 8`. The quotient estimate differs from exact signed division by at most 46 over the 16-bit input range. Both implementations follow the same specification for the other seven opcodes.

## Run the verification

Install GNU Make and Icarus Verilog. The synthesis and netlist targets also require Yosys.

```sh
make test
make test-netlist
```

The RTL test checks both implementations on 67,608 vectors. It covers every opcode, signed edge cases, randomized inputs, and all 65,536 possible values of `N` for opcode `001`. The Yosys-generated generic netlists pass a 2,072-vector subset. `make synth` writes both generic netlists and synthesis logs to `build/`.

In the verified Yosys 0.66 run, the behavioral design mapped to 671 generic cells and the structural design mapped to 491. These counts compare the two implementations under the same synthesis flow.

## Coursework files

[Submitted report](coursework/submitted-report.pdf), [expanded report](coursework/expanded-report.pdf), and [hand-drawn datapath](coursework/hand-drawn-datapath.pdf).
