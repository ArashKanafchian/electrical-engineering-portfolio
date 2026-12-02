# Naive Bayes spam classification

This University of Tehran probability project builds a presence-only Naive Bayes text classifier in Python. The notebook uses a training-only vocabulary, m-estimate smoothing, and log-space scoring. It reports accuracy, precision, recall, and F1, followed by accuracy across ten seeded splits.

## Run the notebook

From this directory, install the dependencies in a virtual environment and execute the notebook.

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r requirements.txt
jupyter nbconvert --to notebook --execute spam_naive_bayes.ipynb \
  --output spam_naive_bayes.executed.ipynb
```

The run writes `word_probabilities.csv` and an executed copy of the notebook. The included CSV contains 60 invented messages. Its scores verify the workflow and should not be used as performance estimates on real email. To use your own authorized data, set `SPAM_DATASET` to a CSV path with `text` and `spam` columns. The labels must be `0` and `1`, with at least five examples per class.

The source submission scored only terms that are present. This public notebook retains that scoring convention, uses a stratified split, and ships with synthetic data so it can run offline after dependency installation.

## Coursework files

[Archived notebook and derived statistics](coursework/). The runnable notebook above uses a synthetic corpus. The archived token table preserves the statistics with identifiers in place of private tokens.
