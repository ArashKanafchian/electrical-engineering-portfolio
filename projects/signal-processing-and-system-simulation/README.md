# Signal Processing and System Simulation

A set of MATLAB and Simulink experiments using FFTs to study synthetic signals and transfer functions to model dynamic systems.

| Experiment | Entry point | What it shows |
| --- | --- | --- |
| Single synthetic echo | `radar_single_target` | Recover Doppler frequency and phase from one FFT peak and estimate speed and range in a classroom model |
| Echo noise sensitivity | `radar_noise_sensitivity` | Sweep additive Gaussian noise with a fixed seed and compare estimation errors |
| Two synthetic echoes | `radar_two_targets` | Recover two simulated targets by separating distinct frequency peaks |
| Music note detection | `music_note_detection` | Synthesize a public-domain melody, isolate notes across silent gaps, and recover note and duration estimates |
| RLC circuit | `rlc_step_response`, `rlc_circuit.slx` | Compare the output step response with the closed-form solution |
| Vehicle suspension | `suspension_impulse_response`, `car_suspension.slx` | Compare three damping regimes in MATLAB and simulate the step response in Simulink |

![RLC circuit step response showing agreement between the analytical solution and numerical simulation](figures/rlc_step_response.png)

## Run

MATLAB R2025b was used for the models. The RLC and suspension MATLAB scripts require Control System Toolbox, and opening or simulating the `.slx` files requires Simulink. From this directory, run `verify_demos` or run an entry point individually. Generated figures and audio are saved in `results/`. The suspension model opens with `open_system('car_suspension')` and uses `B = 2` from its model workspace. The portfolio model drives the state equations with a step directly so it can be compared with the analytical step response.

The noiseless synthetic echoes use an idealized carrier and frequencies centered on FFT bins. The phase-based range estimate assumes a delay within the unambiguous phase interval. These experiments use simulated data.

Original coursework by MohammadReza Kanafchian, University of Tehran. The portfolio version uses local output paths and a public-domain music example with a corrected silence threshold.

## Coursework files

[Submitted report](coursework/submitted-report.pdf), [original MATLAB scripts and audio](coursework/), and [original Simulink models](coursework/original-models/). The top-level scripts and models run the verified demonstrations.
