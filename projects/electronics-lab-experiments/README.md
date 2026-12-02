# Electronics laboratory experiments

A series of eight University of Tehran electronics laboratory studies covering oscilloscope operation, diode circuits, voltage regulation, and transistor bias and amplification. This portfolio collects the experimental methods, simulation figures, and selected numerical results from the submissions.

| Lab | Study | Included evidence |
| --- | --- | --- |
| 1 | Oscilloscope measurement and triggering | Used AC and DC coupling, adjusted probe attenuation, and compared trigger sources, slopes, and levels. Estimated frequency from period and DC offset from the displayed center line. |
| 2 | Diode and Zener diode behavior | Estimated about 0.67 V forward drop with cursor measurements and examined the change in switching behavior with frequency. [Diode current and voltage](figures/diode-current-voltage.png) |
| 3 | Half-wave, center-tapped, and bridge rectifiers | Compared the effect of resistive load and capacitive filtering on the output ripple. [Center-tapped schematic](figures/center-tapped-rectifier.png), [waveform](figures/rectifier-waveform.png) |
| 4 | Voltage regulation and multiplication | Compared a voltage regulator, a Zener shunt regulator, and a Greinacher voltage doubler. The Zener circuit held close to 4.7 V under light load. [Load-regulation data](data/zener-load-regulation.csv) |
| 5 | BJT characteristic curves and bias | Used a PSpice collector current sweep and examined how bias component values affect the transistor operating point. [PSpice sweep](data/bjt-collector-sweep.csv) |
| 6 | Common-emitter amplifier | Compared fixed bias with voltage-divider bias and emitter feedback. In one small-signal simulation, 10.493 mV peak-to-peak input produced about 926.6 mV peak-to-peak output with inversion. [Schematic](figures/common-emitter-schematic.png), [waveform](figures/common-emitter-waveform.png) |
| 7 | Common-emitter gain, impedance, and output swing | Evaluated the Q-point and compared loaded and unloaded output swing. The 1 kΩ load reduced the output swing and allowed an estimate of 677 Ω output resistance. [Bias circuit](figures/voltage-divider-bias.png), [waveform](figures/loaded-amplifier-output.png) |
| 8 | Common-collector and common-base amplifiers | Compared the high input and low output resistance of the common-collector stage with the low input resistance and higher gain of common-base operation. [Common-base gain](figures/common-base-gain.png) |

## Inspect the results

The figures are exported circuit and waveform views. The CSV files contain a PSpice DC sweep and a table transcribed from the documented Zener load test. An empty resistance in the Zener data indicates the no-load reference. The reported voltage changes use the no-load output as the denominator.

The original lab simulations used PSpice and Multisim. This collection contains measurement records rather than a full runnable simulator project for each experiment.

## Coursework files

[Coursework archive](coursework/) with the submitted PDFs for Labs 2 through 8, report notes, original figures, Lab 4 Multisim circuit, and Lab 5 PSpice exports. Lab 1 is represented by its report notes.
