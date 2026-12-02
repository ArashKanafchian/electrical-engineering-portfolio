# Probability simulations

Monte Carlo experiments from a University of Tehran probability assignment compare empirical estimates with theoretical probabilities for three- and five-door Monty Hall games and the occurrence of a target string in random lowercase draws.

## Run

Python 3 is sufficient for the numerical results.

```sh
python3 simulate.py
```

To plot the estimates and their approximate standard errors, install Matplotlib and pass an output path.

```sh
python3 -m pip install matplotlib
python3 simulate.py --plot comparison.png
```

The five-door game has two reveals. On each switch, the contestant chooses uniformly among the other unopened doors. If the current pick wins with probability `p` and `k` doors are still closed, switching wins with probability `(1 - p) / (k - 1)`. This gives exact win probabilities of `1/5`, `2/5`, `4/15`, and `11/30` for stay/stay, stay/switch, switch/stay, and switch/switch. The public script corrects the double-switch comparison value from the submission and uses independent draws across repetitions.

For a word of length `L` in `N` draws, the exact probability is `1 - (1 - 26^-L)^N`. Very rare events may have zero successes in a finite run. Increase `--word-repetitions` or `--word-draws` to explore this. The terminal table remains useful for comparing probabilities that are too small to see on the linear plot.

## Coursework files

[Theory report](coursework/theory-report.pdf), [simulation report](coursework/simulation-report.pdf), and [original Python files](coursework/).
