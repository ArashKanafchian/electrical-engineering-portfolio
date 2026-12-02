"""Compare Monte Carlo estimates with the exact probabilities for two models."""

import argparse
import math
from pathlib import Path
import random


def monty_hall_win(doors, decisions, rng):
    prize = rng.randrange(doors)
    choice = rng.randrange(doors)
    available = set(range(doors))
    for switch in decisions:
        opened = rng.choice(sorted(available - {prize, choice}))
        available.remove(opened)
        if switch:
            choice = rng.choice(sorted(available - {choice}))
    return choice == prize


def monty_hall_exact(doors, decisions):
    win_probability = 1 / doors
    for step, switch in enumerate(decisions, start=1):
        if switch:
            win_probability = (1 - win_probability) / (doors - step - 1)
    return win_probability


def random_word_seen_probability(length, draws):
    return -math.expm1(draws * math.log1p(-(26.0 ** -length)))


def random_word_seen_once(length, draws, rng):
    # Encode lowercase strings as integers, with 0 representing the target.
    space = 26 ** length
    return any(rng.randrange(space) == 0 for _ in range(draws))


def estimate(trials, experiment):
    probability = sum(experiment() for _ in range(trials)) / trials
    return probability, math.sqrt(probability * (1 - probability) / trials)


def results(monty_trials, word_repetitions, word_draws, seed):
    rng = random.Random(seed)
    monty = []
    for doors, choices in (
        (3, [(False,), (True,)]),
        (5, [(False, False), (False, True), (True, False), (True, True)]),
    ):
        for strategy in choices:
            labels = ', '.join('switch' if switch else 'stay' for switch in strategy)
            observed, error = estimate(monty_trials, lambda: monty_hall_win(doors, strategy, rng))
            monty.append((f'{doors} doors: {labels}', observed, monty_hall_exact(doors, strategy), error))
    word = []
    for target in ('eps', 'stats', 'probability'):
        observed, error = estimate(
            word_repetitions, lambda: random_word_seen_once(len(target), word_draws, rng)
        )
        word.append((target, observed, random_word_seen_probability(len(target), word_draws), error))
    return monty, word


def save_plot(monty, word, path):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(2, 1, figsize=(9, 7), constrained_layout=True)
    for axis, rows, title in zip(axes, (monty, word), ('Monty Hall', 'Random word occurrence')):
        labels, estimates, exact, errors = zip(*rows)
        positions = range(len(labels))
        axis.bar([x - .18 for x in positions], estimates, .36, yerr=errors, label='Simulation')
        axis.bar([x + .18 for x in positions], exact, .36, label='Exact probability')
        axis.set(xticks=list(positions), xticklabels=labels, ylabel='Probability', title=title)
        axis.tick_params(axis='x', labelrotation=15)
        axis.legend()
    fig.savefig(path, dpi=160)
    plt.close(fig)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--monty-trials', type=int, default=25_000)
    parser.add_argument('--word-repetitions', type=int, default=500)
    parser.add_argument('--word-draws', type=int, default=1_000)
    parser.add_argument('--seed', type=int, default=123)
    parser.add_argument('--plot', type=Path, help='Write a PNG plot (requires Matplotlib).')
    args = parser.parse_args()
    if min(args.monty_trials, args.word_repetitions, args.word_draws) < 1:
        parser.error('trial, repetition, and draw counts must be positive')

    monty, word = results(args.monty_trials, args.word_repetitions, args.word_draws, args.seed)
    print(f'{"Scenario":30s} {"Simulation":>11s} {"Exact":>11s} {"Std. error":>11s}')
    for label, observed, exact, error in monty + word:
        print(f'{label:30s} {observed:11.5g} {exact:11.5g} {error:11.5g}')
    if args.plot:
        save_plot(monty, word, args.plot)


if __name__ == '__main__':
    main()
