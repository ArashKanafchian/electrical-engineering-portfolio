import random
import string

def random_word(length):
    """Generate a random word from lowercase English letters."""
    return ''.join(random.choice(string.ascii_lowercase) for _ in range(length))

def contains_target(target, num_words=100_000):
    """Check whether `target` appears among `num_words` random words of the same length."""
    length = len(target)
    for _ in range(num_words):
        if random_word(length) == target:
            return True
    return False

# -----------------------------
target_word = "probability"   # ← the target word
num_words_per_run = 100_000   # number of random words in each run
num_repeats = 100             # how many runs to repeat

found_count = 0

for i in range(num_repeats):
    found = contains_target(target_word, num_words_per_run)
    if found:
        found_count += 1
    print(f"Run {i+1}: {'✅ Found' if found else '❌ Not found'}")

# -----------------------------
print("\n------------------------------------")
print(f"Out of {num_repeats} runs (each generating {num_words_per_run:,} words),")
print(f"the word '{target_word}' was found {found_count} times.")
empirical_prob = found_count / num_repeats
print(f"Empirical probability of appearance per run ≈ {empirical_prob:.4f}")

# -----------------------------
# Additional calculation: estimated probability of *at least one appearance*
# (which is essentially the same as above since each run checks "at least once")
print(f"Estimated probability of seeing '{target_word}' at least once in a run ≈ {empirical_prob:.4f}")
