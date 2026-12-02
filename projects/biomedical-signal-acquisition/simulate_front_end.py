"""Idealized differential front end, high-pass filter, and flash ADC."""

from cmath import phase
from math import pi, radians, sin, sqrt


GAIN = 300
REFERENCE_VOLTAGE = 5
REFERENCE_STEPS = 7
SAMPLE_RATE = 500_000
SAMPLE_COUNT = 20_000
NOISE_HZ = 50


def high_pass(frequency, resistance=1_000, capacitance=1e-6):
    scaled_frequency = 2j * pi * frequency * resistance * capacitance
    return scaled_frequency / (1 + scaled_frequency)


def residual_noise(time, first_phase, second_phase, transfer):
    omega_t = 2 * pi * NOISE_HZ * time + phase(transfer)
    amplitude = sqrt(2) * 3e-3 * abs(transfer)
    return amplitude * (sin(omega_t + first_phase) - sin(omega_t + second_phase))


def evaluate(first_phase=0, second_phase=0, filtered=False):
    noise_transfer = high_pass(NOISE_HZ) if filtered else 1
    sensor_transfers = [high_pass(f) if filtered else 1 for f in (55_000, 63_000)]
    peak = 0
    for sample in range(SAMPLE_COUNT):
        time = sample / SAMPLE_RATE
        sensor_a = 1e-3 * abs(sensor_transfers[0]) * sin(2 * pi * 55_000 * time + phase(sensor_transfers[0]))
        sensor_b = 6e-3 * abs(sensor_transfers[1]) * sin(2 * pi * 63_000 * time + phase(sensor_transfers[1]))
        noise = residual_noise(time, first_phase, second_phase, noise_transfer)
        peak = max(peak, GAIN * (sqrt(2) * (sensor_a - sensor_b) + noise))
    lit = sum(peak >= REFERENCE_VOLTAGE * step / REFERENCE_STEPS for step in range(1, REFERENCE_STEPS + 1))
    return peak, lit


if __name__ == '__main__':
    first_phase, second_phase = radians(45), radians(90)
    scenarios = {
        'In-phase interference': evaluate(first_phase, first_phase),
        'Phase-shifted interference': evaluate(first_phase, second_phase),
        'Phase-shifted, with high-pass filter': evaluate(first_phase, second_phase, filtered=True),
    }
    if tuple(count for _, count in scenarios.values()) != (4, 5, 4):
        raise ValueError(f'Unexpected ADC output: {scenarios}')
    for label, (peak, count) in scenarios.items():
        print(f'{label}: {peak:.3f} V, {count} of 7 LEDs on')
