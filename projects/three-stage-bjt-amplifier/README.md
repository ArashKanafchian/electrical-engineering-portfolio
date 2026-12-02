# Three-Stage BJT Amplifier

MohammadReza Kanafchian designed and analyzed a 12 V, AC-coupled BJT amplifier for Electronics I at the University of Tehran. The input is a common-base stage, the middle stage is a PNP common-emitter amplifier, and the output is a common-collector buffer with a split emitter resistor.

![Original PSpice gain sweep](figures/pspice-ac-gain.png)

## Design and results

- The input stage was designed around a 100 Ω small-signal input resistance and a 50 Ω source resistance.
- The original PSpice report compared the predicted overall voltage gain magnitude of 6.73 V/V with about 6.43 V/V in its midband sweep.
- The [companion two-stage study](../bjt-amplifier-distortion) compares distortion near and above the clipping threshold and discusses load and quiescent power.

## Run the portable circuit

Open `amplifier.cir` in LTspice, choose Run, and plot `V(out)` to inspect the AC sweep. The batch equivalent is `LTspice.exe -b amplifier.cir`. LTspice 26.0.2 converged and measured 16.35 dB (about 6.57 V/V) at 20 kHz.

The netlist reconstructs the reported topology and resistor values using self-contained generic transistor models. The original PSpice trace used the simulator's BC368 and Q2N4355 part models. Compare the reconstructed sweep with the original trace with those model differences in mind.

## Coursework files

[Submitted PSpice report](coursework/submitted-report.pdf), [editable report](coursework/report-source.md), and [simulation screenshots](coursework/imgs/).
