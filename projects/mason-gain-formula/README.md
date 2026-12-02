# Mason's Gain Formula in MATLAB

Given a signal-flow graph, this implementation computes its input-to-output transfer function using Mason's rule. It enumerates simple forward paths, simple loops, and mutually non-touching loop sets, then builds the determinant and each path cofactor. Solving the graph's node equations independently checks the transfer function.

## Run

MATLAB with Symbolic Math Toolbox is required. From this directory, run `run_sfg_mason`. The script reports its intermediate results and asserts the exact symbolic transfer function, invariance under node renumbering, and behavior for self-loops, non-touching loops, disconnected outputs, and invalid graphs.

To use a different graph, construct an adjacency matrix where `A(i,j)` represents the gain from node `i` to node `j`, then call `sfg_mason(A, inputNode, outputNode)`. The input node must have no incoming edges. The returned structure includes `transfer`, `paths`, `loops`, `delta`, and the two independent checks.

Original coursework by MohammadReza Kanafchian, University of Tehran.

## Coursework files

[Submitted calculation and MATLAB verification](coursework/submitted-report.pdf), [LaTeX source](coursework/Q4.tex), and [original MATLAB scripts](coursework/).
