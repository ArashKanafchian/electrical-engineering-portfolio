# Biomedical Signal Acquisition Circuit

MohammadReza Kanafchian designed an analog signal-acquisition chain in NI Multisim for Electrical Circuits I at the University of Tehran. The circuit amplifies the difference between two millivolt-scale sources, captures the peak, and compares it against a seven-level reference ladder to display a thermometer code on LEDs.

![Original Multisim schematic](figures/multisim-circuit.png)

## Run the project

```sh
python3 simulate_front_end.py
```

The portable model exercises common-mode cancellation, phase-shifted 50 Hz noise, and an ideal first-order high-pass filter. The check expects four, five, and four lit LEDs respectively. The original schematic image records the Multisim components and settings. The coursework archive includes the native circuit and a full set of results.

The coursework brief specified 50 Hz interference. The archived Multisim screenshots use a 50 kHz source in their shortened time-base examples. The Python demonstration uses 50 Hz and models the detector as an ideal peak hold, so it illustrates the mechanism without reproducing the device-level transients of those examples.

## Coursework files

The [54-page submission](coursework/submitted-report.pdf) includes the design brief, circuit calculations, Multisim screenshots, and results. The [native Multisim project](coursework/DifAmp%2BSupply%2BADC.ms14) retains the schematic with workstation metadata removed. The portable Python model above was run here. The native file was checked by decoding its complete schematic payload after repackaging.
