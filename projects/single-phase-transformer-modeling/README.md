# Single-Phase Transformer Modeling

A nominal 230 V to 40 V, 50 Hz transformer modeled in Simulink and Simscape Electrical. The model uses a nonlinear magnetic core, a 230-to-40 turns ratio, winding resistance, and leakage reluctance. Open-circuit and reduced-voltage short-circuit simulations estimate the transformer equivalent circuit referred to the primary.

[View the complete transformer model diagram](figures/transformer_model.png).

## Run

MATLAB R2025b with Simulink, Simscape, and Simscape Electrical is required. From this directory, run `run_transformer_tests`. The harness instruments the complete model in memory, simulates a near-open secondary at nominal voltage and a near-short secondary at 10% of nominal voltage, and extracts RMS voltage, RMS current, active power, and reactive power from the steady-state fundamental. It sets the secondary winding resistance to the report value of 0.5 Ω, returns measurement and parameter outputs, and checks the resulting series resistance and leakage inductance against the original project. The recovered model uses a single-valued nonlinear magnetization curve. Its steady-state active power is unsuitable for estimating core loss, so the harness reports only magnetizing inductance for the open-circuit branch.

- `trans.slx` is the nearly ideal, near-open-circuit model used to start the design.
- `trans_leakage_coilres.slx` adds winding resistance and leakage paths.
- `run_transformer_tests.m` is the portfolio reproduction harness for the open- and short-circuit tests.

## Verification

In MATLAB R2025b, the test harness returned a near-open secondary voltage of 39.88 V, series resistance of 21.53 Ω, and leakage inductance of 83.1 mH. It estimated a magnetizing inductance of 13.73 H from the saved model. The nonlinear magnetic model produces a Simulink algebraic-loop diagnostic and the solver resolves the loop during simulation.

## Original report results

| Test | Primary voltage | Primary current | Active power | Reactive power |
| --- | ---: | ---: | ---: | ---: |
| Open circuit | 229.9 V | 71.88 mA | 3.468 W | 11.15 VAR |
| Short circuit at reduced voltage | 22.98 V | 678.4 mA | 9.87 W | 12.05 VAR |

The archived short-circuit measurements give 21.45 Ω series resistance and 83.3 mH leakage inductance. A separate calculation from magnetic reluctance gave approximately 83.1 mH. The open-circuit results give approximately 15.24 kΩ core-loss resistance and 15.08 H magnetizing inductance. Run `reproduce_report_parameters` in base MATLAB to recompute the four equivalent-circuit values from these archived simulation measurements.

Original coursework by MohammadReza Kanafchian, University of Tehran.

## Coursework files

[Submitted report](coursework/submitted-report.pdf), [simulation figures](coursework/figures/), and [original Simulink variants](coursework/original-models/).
