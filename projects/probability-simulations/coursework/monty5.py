import random
import matplotlib.pyplot as plt
import numpy as np

# ===================================================
# 🎯 PURPOSE
# ---------------------------------------------------
# Simulate the "5-Box Monty Hall" problem.
# ===================================================

random.seed(123)


def monty_hall_5(strategy=("stay", "stay")):
    """Simulate one round of the 5-box Monty Hall game."""
    boxes = [0, 0, 0, 0, 1]
    random.shuffle(boxes)
    choice = random.randint(0, 4)

    # --- Step 1: Host opens one empty box ---
    possible_to_open1 = [i for i in range(5) if i != choice and boxes[i] == 0]
    opened1 = random.choice(possible_to_open1)

    if strategy[0] == "switch":
        remaining1 = [i for i in range(5) if i not in (choice, opened1)]
        choice = random.choice(remaining1)

    # --- Step 2: Host opens another empty box ---
    possible_to_open2 = [i for i in range(5)
                         if i not in (choice, opened1) and boxes[i] == 0]
    opened2 = random.choice(possible_to_open2)

    if strategy[1] == "switch":
        remaining2 = [i for i in range(5) if i not in (choice, opened1, opened2)]
        choice = random.choice(remaining2)

    return boxes[choice] == 1


def simulate(strategy, n_games):
    """Run n_games rounds for a given strategy and return win rate."""
    wins = sum(monty_hall_5(strategy) for _ in range(n_games))
    return wins / n_games


strategies = {
    "Stay, Stay": ("stay", "stay"),
    "Stay, Switch": ("stay", "switch"),
    "Switch, Stay": ("switch", "stay"),
    "Switch, Switch": ("switch", "switch"),
}

theoretical = {
    "Stay, Stay": 1/5,          # 0.20
    "Stay, Switch": 2/5,        # 0.40
    "Switch, Stay": 4/15,       # ≈0.2667
    "Switch, Switch": 4/15      # ≈0.2667
}

# Run simulations
trials = [10, 100, 1000, 10000]
results = {}
errors = {}

for t in trials:
    results[t] = {}
    errors[t] = {}
    for name, strat in strategies.items():
        rate = simulate(strat, t)
        results[t][name] = rate
        # Compute standard error (approx) for a proportion:
        errors[t][name] = np.sqrt(rate * (1 - rate) / t)

# ===================================================
# 📊 Plot results in a 2×2 grid (with error bars)
# ===================================================
fig, axes = plt.subplots(2, 2, figsize=(12, 8))
axes = axes.flatten()

for idx, t in enumerate(trials):
    ax = axes[idx]
    keys = list(results[t].keys())
    sim_vals = [results[t][k] for k in keys]
    theo_vals = [theoretical[k] for k in keys]
    ses = [errors[t][k] for k in keys]
    x = np.arange(len(keys))

    ax.bar(x - 0.2, sim_vals, width=0.4,
           label=f"Simulation ({t} trials)", color="#4C72B0")
    ax.bar(x + 0.2, theo_vals, width=0.4,
           label="Theoretical", color="#DD8452")

    # Add error bars for the simulation bars:
    ax.errorbar(x - 0.2, sim_vals, yerr=ses, fmt='none', ecolor='black', capsize=5)

    ax.set_xticks(x)
    ax.set_xticklabels(keys, rotation=20)
    ax.set_ylim(0, 0.6)
    ax.set_ylabel("Win Probability")
    ax.set_title(f"{t} Simulations (± SE shown)")
    ax.legend()

plt.suptitle("5-Box Monty Hall Simulation vs Theory with Error Bars", fontsize=16)
plt.tight_layout(rect=[0, 0, 1, 0.96])
plt.show()
