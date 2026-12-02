import random
import string

def random_word(length):
    """Generate a random word of the given length from lowercase English letters."""
    return ''.join(random.choice(string.ascii_lowercase) for _ in range(length))

def check_word_in_randoms(target, num_words=10**6):
    """Check whether `target` appears among `num_words` random words of the same length."""
    length = len(target)
    found = False

    for i in range(num_words):
        w = random_word(length)
        if w == target:
            found = True
            print(f"✅ Found '{target}' at position {i+1}")
            break

    if not found:
        print(f"❌ '{target}' not found among {num_words:,} random words.")

# ------------------- Example run -------------------
target_word = "eps"   # Change the target word here
check_word_in_randoms(target_word)
