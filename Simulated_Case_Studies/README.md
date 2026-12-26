# Simulated Case Studies

This file contains the analysis functions used in the manuscript to evaluate the simulations for Models 1-6, as well as the code used to run the analysis and produce Tables 3-4

| Argument | Data-generating mechanism |
| --- | --- |
| `case1` | Correctly specified model |
| `case2` | Skew-$t$ mixture for facility-level variables |
| `case3` | Burr link for individual compliance |
| `case4` | Covariate interactions in the outcome model |
| `case5` | Weaker separation between latent implementation strata |
| `case6` | Case 1 mechanism with cluster sizes of 10 and 30, balanced across arms |


For reproducibility, the simulation seed is set to 10.


## Simulation Results

The simulation results required to reproduce Tables 2–4
are available through [GitHub Releases](https://github.com/nickalewis/Quantifying-unit-level-feature-importance-/releases/tag/v1.0.0).

Download the five .rda files and place them in the results/
directory before running the table generation script.
