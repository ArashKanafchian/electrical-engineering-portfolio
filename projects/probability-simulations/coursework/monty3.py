import random
import matplotlib.pyplot as plt
import numpy as np

random.seed(123)

def monty_hall_3(strategy="stay"):
    doors = [0,0,1]
    random.shuffle(doors)
    choice = random.randint(0,2)

    possible_to_open = [i for i in range(3) if i!=choice and doors[i]==0]
    opened = random.choice(possible_to_open)

    if strategy=="switch":
        remaining = [i for i in range(3) if i not in (choice,opened)]
        choice = remaining[0]

    return doors[choice]==1

def simulate_3(strategy, n_games):
    wins = sum(monty_hall_3(strategy) for _ in range(n_games))
    return wins / n_games

strategies = {"Stay":"stay","Switch":"switch"}
theoretical = {"Stay":1/3, "Switch":2/3}

trials = [10, 100, 1000, 10000]
results = {}
errors  = {}

for t in trials:
    results[t] = {}
    errors[t]  = {}
    for name, strat in strategies.items():
        win_rate = simulate_3(strat, t)
        results[t][name] = win_rate
        # standard error of proportion:
        se = np.sqrt(win_rate * (1 - win_rate) / t)
        errors[t][name] = se

fig, axes = plt.subplots(2,2, figsize=(12,8))
axes = axes.flatten()

for idx, t in enumerate(trials):
    ax = axes[idx]
    names = list(results[t].keys())
    sim_vals = [results[t][n] for n in names]
    theo_vals = [theoretical[n] for n in names]
    ses      = [errors[t][n] for n in names]
    x = np.arange(len(names))

    ax.bar(x - 0.2, sim_vals, width=0.4, label=f"Simulation ({t} trials)", color="#4C72B0")
    ax.bar(x + 0.2, theo_vals, width=0.4, label="Theoretical",     color="#DD8452")

    # Add error bars on simulation bars
    ax.errorbar(x - 0.2, sim_vals, yerr=ses, fmt='none', ecolor='black', capsize=5)

    ax.set_xticks(x)
    ax.set_xticklabels(names, rotation=20)
    ax.set_ylim(0,1.0)
    ax.set_ylabel("Win Probability")
    ax.set_title(f"{t} Simulations")
    ax.legend()

plt.suptitle("3-Door Monty Hall: Simulation vs Theory + Error Bars", fontsize=16)
plt.tight_layout(rect=[0,0,1,0.96])
plt.show()
