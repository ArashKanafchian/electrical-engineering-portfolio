import random
import string
import matplotlib.pyplot as plt
import numpy as np

# -----------------------------
def generate_random_words(num_words, length, seed):
    """تولید مجموعه‌ای از کلمات تصادفی با seed مشخص"""
    random.seed(seed)
    return [''.join(random.choice(string.ascii_lowercase) for _ in range(length)) for _ in range(num_words)]

def simulate_seen_probability(target, num_words, repetitions=5, seed=123):
    """شبیه‌سازی احتمال دیده شدن کلمه در num_words تولید تصادفی (seed ثابت بین اجراها، متفاوت بین num_words)"""
    length = len(target)
    found_count = 0

    for _ in range(repetitions):
        # برای هر مقدار num_words از seed متفاوت ولی reproducible استفاده کن
        words = generate_random_words(num_words, length, seed + num_words)
        if target in words:
            found_count += 1
    return found_count / repetitions

def theoretical_seen_probability(word, num_words):
    """احتمال تئوری دیده شدن کلمه حداقل یک‌بار"""
    p = (1 / 26) ** len(word)
    return 1 - (1 - p) ** num_words

# -----------------------------
words = ["eps", "stats", "probability"]
trial_counts = [10, 100, 1000, 10_000, 100_000, 1_000_000]

plt.figure(figsize=(9,6))

for word in words:
    theo_probs = [theoretical_seen_probability(word, n) for n in trial_counts]
    sim_probs = [simulate_seen_probability(word, n, repetitions=5, seed=123) for n in trial_counts]

    # چاپ نتایج عددی
    print(f"\nWord: {word}")
    print(f"{'N':<10}{'Theo.Prob':<20}{'Sim.Prob'}")
    for n, t, s in zip(trial_counts, theo_probs, sim_probs):
        print(f"{n:<10}{t:<20.3e}{s:.3e}")

    # رسم دو منحنی برای هر کلمه
    plt.plot(trial_counts, theo_probs, linestyle='--', marker='o', label=f"{word} (theoretical)")
    plt.plot(trial_counts, sim_probs, linestyle='-', marker='x', label=f"{word} (simulated)")

# -----------------------------
plt.xscale('log')
plt.xlabel("Number of Generated Words (log scale)")
plt.ylabel("Probability of Seeing Word At Least Once")
plt.title("Theoretical vs Simulated Probability of Seeing Words (Fixed Seed per N)")
plt.legend(title="Legend", fontsize=8)
plt.grid(True, which="both", linestyle="--", alpha=0.6)
plt.tight_layout()
plt.show()
