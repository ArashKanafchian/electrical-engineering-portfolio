"""Recalculate THD from the original PSpice amplitudes, in millivolts."""

from math import hypot


def thd_percent(fundamental, harmonics):
    return 100 * hypot(*harmonics) / fundamental


if __name__ == '__main__':
    results = (
        ('Near clipping onset', 636.945, (3.4181, 2.6149, 0.188375), 0.676),
        ('Clipped', 668.838, (92.467, 108.839, 34.803), 21.98),
    )
    for label, fundamental, harmonics, expected in results:
        thd = thd_percent(fundamental, harmonics)
        if abs(thd - expected) > 0.03:
            raise ValueError(f'THD outside the report tolerance: {thd:.3f}%')
        print(f'{label}: {thd:.3f}% THD')
