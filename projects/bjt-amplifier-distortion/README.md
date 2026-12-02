# BJT Amplifier Distortion and Power

MohammadReza Kanafchian analyzed the common-emitter and emitter-follower stages of the [three-stage amplifier](../three-stage-bjt-amplifier) in PSpice for Electronics I at the University of Tehran. The analysis compared 10 kHz operation near the clipping threshold and under stronger overdrive.

![Two-stage PSpice schematic](figures/pspice-schematic.png)

| Input peak | Fundamental | Total harmonic distortion |
| --- | --- | --- |
| 4.5 V | 636.945 mV | 0.676% |
| 6.75 V | 668.838 mV | 21.98% |

The original report also derived quiescent DC power, output-transistor dissipation, average load power, and conversion efficiency. To reproduce the THD calculation for harmonics 2 through 4 from the report's FFT magnitudes, run:

```sh
python3 harmonic_distortion.py
```

The schematic gives the component values and transient source settings for reconstructing the original circuit in PSpice.

## Coursework files

[Submitted PSpice report](coursework/submitted-report.pdf), [editable report](coursework/report-source.md), and [figures and calculations](coursework/).
