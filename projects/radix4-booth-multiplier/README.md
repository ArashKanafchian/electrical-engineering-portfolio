# 16-bit radix-4 Booth multiplier

A sequential SystemVerilog multiplier for signed 16-bit operands and a signed 32-bit product. The design reuses one adder over eight radix-4 iterations. I developed it for Digital Logic Design coursework at the University of Tehran.

## Design

The controller decodes a three-bit Booth window into `0`, `+B`, `+2B`, `-B`, or `-2B`. Each iteration adds that value to the partial product and arithmetically shifts the combined register by two bits. The [datapath](rtl/datapath.sv) implements the register, adder, and multiplicand selector. The [controller](rtl/controller.sv) drives their control signals.

| Port | Behavior |
| --- | --- |
| `clk` | Rising-edge clock |
| `rst` | Active-high asynchronous reset |
| `start` | Assert while `ready` is high. Deassert before the operand-capture edge. |
| `ABus`, `BBus` | Signed two's-complement operands, held stable until the capture edge |
| `ready` | High when idle or when the latest result is available |
| `outBus` | Signed 32-bit product, valid after `ready` returns high |

The first rising edge with `start` high accepts the request. The controller captures the inputs on the next rising edge with `start` low. The result is available eight rising edges after capture.

## Run the verification

Install GNU Make and Icarus Verilog. The synthesis and netlist targets also require Yosys.

```sh
make test
make test-netlist
```

The RTL test checks 69,642 products against signed multiplication and checks the ready handshake on every transaction. It covers the seven original course vectors, every first operand with the second operand fixed at `-32768`, and 4,096 randomized pairs. The Yosys-generated generic netlist passes a 4,106-vector subset. `make synth` writes the generic netlist and log to `build/`.

The coursework also included a 45 nm ASIC synthesis study and Cyclone IV E FPGA timing simulation. The portfolio version adds one guard bit to the adder and partial-product register. This represents `-2 × -32768` without overflow and fixes the `2 × -32768` boundary case. The results above are from a fresh generic synthesis and simulation of the revised design.

## Coursework files

[Final report](coursework/submitted-report.pdf), [editable report](coursework/report-source.md), [waveforms and figures](coursework/Figures/), and [original RTL, simulation, and synthesis artifacts](coursework/original-design/). The original design is the coursework record. Use the `rtl/` and `tests/` directories above for the revised, verified design.
