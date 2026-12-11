# Benchmarks

Symmetry-resolved basis construction and representative-state lookup speed, compared against [XDiag.jl](https://github.com/awietek/XDiag.jl) and [QuSpin](https://quspin.github.io/QuSpin/). SymBasis is benchmarked against its own dev checkout; XDiag.jl and QuSpin are whatever their latest released versions were at the time this page was generated. Regenerated automatically on every SymBasis release.

Threads are left at each library's own defaults (`JULIA_NUM_THREADS=auto`, `OMP_NUM_THREADS` unset) rather than pinned to 1 -- these numbers reflect out-of-the-box performance, not a strictly single-threaded comparison.

Sweep: `BENCH_SWEEP=quick`

```@example benchmarks
using CairoMakie # hide
CairoMakie.activate!(type = "svg") # hide
include(joinpath(@__DIR__, "..", "..", "benchmark", "plotting.jl")) # hide
nothing # hide
```

### Spin-1/2 — basis construction

```@example benchmarks
plot_construction("spin", "Spin-1/2")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 8.294e-06 ± 1e-05 s | 4.554e-06 ± 8.2e-06 s | 3.146e-05 ± 1.7e-05 s | 0.55x | 3.79x |
| 8 | U1+T(k=0) | 10 | 1.217e-05 ± 1.5e-05 s | 7.276e-05 ± 9.7e-05 s | 3.43e-05 ± 1.1e-05 s | 5.98x | 2.82x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 0.0001333 ± 4.2e-05 s | 0.0001107 ± 4.1e-05 s | 3.846e-05 ± 1.1e-05 s | 0.83x | 0.29x |
| 10 | U1 | 252 | 1.707e-05 ± 1.4e-05 s | 4.372e-06 ± 7.4e-06 s | 2.864e-05 ± 1.3e-05 s | 0.26x | 1.68x |
| 10 | U1+T(k=0) | 26 | 4.209e-05 ± 3.6e-05 s | 7.257e-05 ± 3.6e-05 s | 4.216e-05 ± 9.3e-06 s | 1.72x | 1.00x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 6.096e-05 ± 3.2e-05 s | 0.0001796 ± 4.6e-05 s | 5.21e-05 ± 8.3e-06 s | 2.95x | 0.85x |
| 12 | U1 | 924 | 3.929e-05 ± 1.7e-05 s | 4.565e-06 ± 7.1e-06 s | 3.443e-05 ± 8.6e-06 s | 0.12x | 0.88x |
| 12 | U1+T(k=0) | 80 | 7.682e-05 ± 3.2e-05 s | 0.0001579 ± 3.3e-05 s | 8.012e-05 ± 9.6e-06 s | 2.06x | 1.04x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.0003124 ± 0.0003 s | 0.0003323 ± 4.7e-05 s | 0.0001212 ± 1.8e-05 s | 1.06x | 0.39x |
| 14 | U1 | 3432 | 0.0002674 ± 3.1e-05 s | 5.314e-06 ± 7.6e-06 s | 5.754e-05 ± 1.1e-05 s | 0.02x | 0.22x |
| 14 | U1+T(k=0) | 246 | 0.0001961 ± 4.8e-05 s | 0.0004806 ± 2.8e-05 s | 0.0002151 ± 9.1e-06 s | 2.45x | 1.10x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0005037 ± 0.00035 s | 0.0007568 ± 4.6e-05 s | 0.0003522 ± 1.3e-05 s | 1.50x | 0.70x |
| 16 | U1 | 12870 | 0.002205 ± 0.0018 s | 7.026e-06 ± 8.8e-06 s | 0.0001437 ± 1.2e-05 s | 0.00x | 0.07x |
| 16 | U1+T(k=0) | 810 | 0.0006251 ± 0.00018 s | 0.002279 ± 0.00064 s | 0.0007422 ± 1.6e-05 s | 3.65x | 1.19x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.001144 ± 0.00051 s | 0.002597 ± 0.00081 s | 0.001255 ± 1.9e-05 s | 2.27x | 1.10x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 3.336e-07 ± 1.9e-09 s | N/A (no decoupled API) | 2.056e-07 ± 1.2e-09 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 8.544e-06 ± 1.1e-05 s | 5.101e-06 ± 8.1e-06 s | 3.732e-05 ± 1.2e-05 s | 0.60x | 4.37x |
| 8 | U1+T(k=0) | 9 | 1.437e-05 ± 1.5e-05 s | 5.359e-05 ± 2.8e-05 s | 4.72e-05 ± 1.1e-05 s | 3.73x | 3.28x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 0.0004399 ± 0.00093 s | 0.0001138 ± 4e-05 s | 5.373e-05 ± 1.3e-05 s | 0.26x | 0.12x |
| 10 | U1 | 252 | 1.708e-05 ± 1.4e-05 s | 4.456e-06 ± 7.6e-06 s | 3.675e-05 ± 6.6e-06 s | 0.26x | 2.15x |
| 10 | U1+T(k=0) | 26 | 4.181e-05 ± 3.8e-05 s | 7.729e-05 ± 3.6e-05 s | 5.539e-05 ± 7.2e-06 s | 1.85x | 1.33x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0001523 ± 2.2e-05 s | 0.0001878 ± 5.3e-05 s | 6.879e-05 ± 1.1e-05 s | 1.23x | 0.45x |
| 12 | U1 | 924 | 3.805e-05 ± 1.7e-05 s | 4.62e-06 ± 8.5e-06 s | 4.663e-05 ± 8.9e-06 s | 0.12x | 1.23x |
| 12 | U1+T(k=0) | 76 | 0.0002607 ± 0.00026 s | 0.0001772 ± 3.2e-05 s | 9.93e-05 ± 1.3e-05 s | 0.68x | 0.38x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 0.0003281 ± 0.00025 s | 0.0003524 ± 4.3e-05 s | 0.0001431 ± 9.3e-06 s | 1.07x | 0.44x |
| 14 | U1 | 3432 | 0.0005929 ± 0.00066 s | 5.765e-06 ± 8.6e-06 s | 7.445e-05 ± 1e-05 s | 0.01x | 0.13x |
| 14 | U1+T(k=0) | 246 | 0.000201 ± 5e-05 s | 0.0005784 ± 4.3e-05 s | 0.0002169 ± 1.3e-05 s | 2.88x | 1.08x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0002313 ± 3.5e-05 s | 0.0008484 ± 5.6e-05 s | 0.0003485 ± 9.5e-06 s | 3.67x | 1.51x |
| 16 | U1 | 12870 | 0.001141 ± 0.00092 s | 7.525e-06 ± 1e-05 s | 0.0001404 ± 1.3e-05 s | 0.01x | 0.12x |
| 16 | U1+T(k=0) | 809 | 0.0006498 ± 0.00037 s | 0.002339 ± 3.2e-05 s | 0.0007339 ± 1.3e-05 s | 3.60x | 1.13x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0007644 ± 8.8e-05 s | 0.002851 ± 6.6e-05 s | 0.001245 ± 1.3e-05 s | 3.73x | 1.63x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 3.915e-07 ± 1.5e-09 s | N/A (no decoupled API) | 1.952e-06 ± 5.3e-09 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 8.883e-06 ± 1.1e-05 s | 6.172e-06 ± 1e-05 s | 4.578e-05 ± 1.3e-05 s | 0.69x | 5.15x |
| 4 | U1+T(k=0) | 10 | 1.223e-05 ± 1.5e-05 s | 3.716e-05 ± 3.2e-05 s | 5.034e-05 ± 1.1e-05 s | 3.04x | 4.12x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.47e-05 ± 1.6e-05 s | 6.029e-05 ± 4.5e-05 s | 5.668e-05 ± 1.1e-05 s | 4.10x | 3.85x |
| 6 | U1 | 400 | 3.344e-05 ± 2.3e-05 s | 5.892e-06 ± 1.1e-05 s | 5.009e-05 ± 7.7e-06 s | 0.18x | 1.50x |
| 6 | U1+T(k=0) | 68 | 0.0001321 ± 5.2e-05 s | 5.106e-05 ± 4e-05 s | 9.485e-05 ± 1.1e-05 s | 0.39x | 0.72x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 0.0008913 ± 0.00086 s | 9.982e-05 ± 4.9e-05 s | 0.000143 ± 1.2e-05 s | 0.11x | 0.16x |
| 8 | U1 | 4900 | 0.0004942 ± 0.00012 s | 6.141e-06 ± 1e-05 s | 0.0001555 ± 8.2e-06 s | 0.01x | 0.31x |
| 8 | U1+T(k=0) | 618 | 0.0007769 ± 0.00088 s | 0.0001102 ± 3.2e-05 s | 0.0005374 ± 2.6e-05 s | 0.14x | 0.69x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.0008181 ± 0.0006 s | 0.0002326 ± 5.5e-05 s | 0.0009189 ± 1.4e-05 s | 0.28x | 1.12x |
| 10 | U1 | 63504 | 0.00627 ± 0.00052 s | 6.933e-06 ± 1.1e-05 s | 0.001122 ± 2.4e-05 s | 0.00x | 0.18x |
| 10 | U1+T(k=0) | 6352 | 0.005052 ± 0.00072 s | 0.0003279 ± 4.4e-05 s | 0.006742 ± 4.3e-05 s | 0.06x | 1.33x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.007012 ± 0.00055 s | 0.0007257 ± 5.8e-05 s | 0.01169 ± 3.7e-05 s | 0.10x | 1.67x |
| 12 | U1 | 853776 | 0.0743 ± 0.014 s | 7.088e-06 ± 1e-05 s | 0.01774 ± 0.00034 s | 0.00x | 0.24x |
| 12 | U1+T(k=0) | 71188 | 0.05432 ± 0.0038 s | 0.001917 ± 0.0012 s | 0.09385 ± 0.00041 s | 0.04x | 1.73x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.09176 ± 0.0056 s | 0.003905 ± 0.0011 s | 0.1638 ± 0.0013 s | 0.04x | 1.79x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.414e-06 ± 4.8e-09 s | N/A (no decoupled API) | 2.475e-06 ± 4.1e-07 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 2.389e-05 ± 3.4e-05 s | 6.012e-06 ± 8.2e-06 s | 4.568e-05 ± 1.3e-05 s | 0.25x | 1.91x |
| 6 | U1+T(k=0) | 26 | 2.206e-05 ± 1.8e-05 s | 0.0004476 ± 0.0013 s | 6.211e-05 ± 1.1e-05 s | 20.29x | 2.82x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 9.416e-05 ± 8.1e-05 s | 0.000857 ± 0.0025 s | 6.834e-05 ± 1e-05 s | 9.10x | 0.73x |
| 8 | U1 | 1107 | 0.0004676 ± 0.00095 s | 6.549e-06 ± 8.1e-06 s | 8.343e-05 ± 7.9e-06 s | 0.01x | 0.18x |
| 8 | U1+T(k=0) | 142 | 0.0001607 ± 5.2e-05 s | 0.0002027 ± 2.8e-05 s | 0.0002194 ± 1.2e-05 s | 1.26x | 1.37x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0005344 ± 0.00096 s | 0.0003031 ± 4.1e-05 s | 0.0002604 ± 1.4e-05 s | 0.57x | 0.49x |
| 10 | U1 | 8953 | 0.0007345 ± 0.00016 s | 1.171e-05 ± 1e-05 s | 0.0003114 ± 1.1e-05 s | 0.02x | 0.42x |
| 10 | U1+T(k=0) | 902 | 0.0008078 ± 0.00019 s | 0.001596 ± 9.9e-05 s | 0.00162 ± 2.3e-05 s | 1.98x | 2.01x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.00134 ± 0.00063 s | 0.002017 ± 4.8e-05 s | 0.001911 ± 1.8e-05 s | 1.50x | 1.43x |
| 12 | U1 | 73789 | 0.005767 ± 0.0017 s | 2.892e-05 ± 1.2e-05 s | 0.002341 ± 3.6e-05 s | 0.01x | 0.41x |
| 12 | U1+T(k=0) | 6166 | 0.006407 ± 0.00063 s | 0.01508 ± 4.7e-05 s | 0.01535 ± 2.6e-05 s | 2.35x | 2.40x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.01041 ± 0.0019 s | 0.01761 ± 0.0014 s | 0.01825 ± 4.7e-05 s | 1.69x | 1.75x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.831e-06 ± 9.4e-08 s | N/A (no decoupled API) | 3.594e-07 ± 2.2e-09 s |

