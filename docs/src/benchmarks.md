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
| 8 | U1 | 70 | 8.257e-06 ± 1.1e-05 s | 5.833e-06 ± 8.9e-06 s | 3.11e-05 ± 1.5e-05 s | 0.71x | 3.77x |
| 8 | U1+T(k=0) | 10 | 1.32e-05 ± 1.5e-05 s | 0.0002465 ± 0.00064 s | 3.405e-05 ± 1.1e-05 s | 18.67x | 2.58x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 0.000156 ± 4.3e-05 s | 0.0001169 ± 3.7e-05 s | 3.775e-05 ± 1.1e-05 s | 0.75x | 0.24x |
| 10 | U1 | 252 | 1.843e-05 ± 1.5e-05 s | 4.465e-06 ± 8.7e-06 s | 2.871e-05 ± 9.6e-06 s | 0.24x | 1.56x |
| 10 | U1+T(k=0) | 26 | 0.0003568 ± 0.00012 s | 6.81e-05 ± 3e-05 s | 4.14e-05 ± 8.6e-06 s | 0.19x | 0.12x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0003013 ± 0.00021 s | 0.000175 ± 4.1e-05 s | 5.221e-05 ± 8.9e-06 s | 0.58x | 0.17x |
| 12 | U1 | 924 | 2.112e-05 ± 1.3e-05 s | 4.805e-06 ± 7.6e-06 s | 3.359e-05 ± 5.9e-06 s | 0.23x | 1.59x |
| 12 | U1+T(k=0) | 80 | 0.0002581 ± 0.00055 s | 0.000158 ± 3e-05 s | 8.056e-05 ± 9.2e-06 s | 0.61x | 0.31x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.0003899 ± 0.00031 s | 0.0003273 ± 4.6e-05 s | 0.0001169 ± 1.2e-05 s | 0.84x | 0.30x |
| 14 | U1 | 3432 | 9.357e-05 ± 3.2e-05 s | 5.724e-06 ± 8.5e-06 s | 5.598e-05 ± 6.4e-06 s | 0.06x | 0.60x |
| 14 | U1+T(k=0) | 246 | 0.0001479 ± 3.2e-05 s | 0.0004917 ± 9.8e-05 s | 0.0002155 ± 9.8e-06 s | 3.32x | 1.46x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0003747 ± 0.00025 s | 0.0007586 ± 4.4e-05 s | 0.0003454 ± 2.2e-05 s | 2.02x | 0.92x |
| 16 | U1 | 12870 | 0.0005511 ± 0.00025 s | 7.548e-06 ± 1e-05 s | 0.0001403 ± 1e-05 s | 0.01x | 0.25x |
| 16 | U1+T(k=0) | 810 | 0.0004789 ± 9.8e-05 s | 0.001787 ± 2.7e-05 s | 0.0007886 ± 8.1e-05 s | 3.73x | 1.65x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.0008243 ± 0.00028 s | 0.002353 ± 5.4e-05 s | 0.001217 ± 2e-05 s | 2.85x | 1.48x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 3.371e-07 ± 1.3e-09 s | N/A (no decoupled API) | 2.055e-07 ± 1.2e-09 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 8.167e-06 ± 1e-05 s | 4.542e-06 ± 8.1e-06 s | 3.929e-05 ± 1.3e-05 s | 0.56x | 4.81x |
| 8 | U1+T(k=0) | 9 | 1.342e-05 ± 1.5e-05 s | 5.397e-05 ± 2.9e-05 s | 4.467e-05 ± 9.4e-06 s | 4.02x | 3.33x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 6.647e-05 ± 4.3e-05 s | 0.0001157 ± 4e-05 s | 5.052e-05 ± 1e-05 s | 1.74x | 0.76x |
| 10 | U1 | 252 | 1.409e-05 ± 1.9e-05 s | 5.383e-06 ± 8.9e-06 s | 3.903e-05 ± 1.3e-05 s | 0.38x | 2.77x |
| 10 | U1+T(k=0) | 26 | 4.17e-05 ± 3.4e-05 s | 7.497e-05 ± 3e-05 s | 5.658e-05 ± 8.9e-06 s | 1.80x | 1.36x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 7.643e-05 ± 4.4e-05 s | 0.0001864 ± 3.8e-05 s | 6.863e-05 ± 8.5e-06 s | 2.44x | 0.90x |
| 12 | U1 | 924 | 1.945e-05 ± 1.4e-05 s | 5.252e-06 ± 7.4e-06 s | 4.752e-05 ± 8.1e-06 s | 0.27x | 2.44x |
| 12 | U1+T(k=0) | 76 | 0.0004164 ± 0.00094 s | 0.0001764 ± 3.4e-05 s | 9.909e-05 ± 9.1e-06 s | 0.42x | 0.24x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 0.0004005 ± 0.00061 s | 0.0003491 ± 4.9e-05 s | 0.0001432 ± 1e-05 s | 0.87x | 0.36x |
| 14 | U1 | 3432 | 0.0002569 ± 0.00023 s | 5.635e-06 ± 8e-06 s | 7.636e-05 ± 8.2e-06 s | 0.02x | 0.30x |
| 14 | U1+T(k=0) | 246 | 0.000212 ± 6.3e-05 s | 0.0009406 ± 0.0012 s | 0.0002186 ± 1.8e-05 s | 4.44x | 1.03x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0004815 ± 0.00033 s | 0.0008613 ± 6.3e-05 s | 0.000336 ± 1.1e-05 s | 1.79x | 0.70x |
| 16 | U1 | 12870 | 0.0006382 ± 0.00042 s | 7.818e-06 ± 1e-05 s | 0.0001388 ± 7.8e-06 s | 0.01x | 0.22x |
| 16 | U1+T(k=0) | 809 | 0.0005644 ± 0.00028 s | 0.002333 ± 3.2e-05 s | 0.000736 ± 1.3e-05 s | 4.13x | 1.30x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0007765 ± 5.5e-05 s | 0.003777 ± 0.0023 s | 0.001206 ± 5.2e-06 s | 4.86x | 1.55x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 3.945e-07 ± 1.3e-09 s | N/A (no decoupled API) | 1.93e-06 ± 1.4e-08 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 8.93e-06 ± 1.1e-05 s | 5.921e-06 ± 1e-05 s | 4.465e-05 ± 1.3e-05 s | 0.66x | 5.00x |
| 4 | U1+T(k=0) | 10 | 1.372e-05 ± 1.6e-05 s | 3.433e-05 ± 3.2e-05 s | 5.139e-05 ± 1.2e-05 s | 2.50x | 3.74x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.838e-05 ± 1.7e-05 s | 0.0004453 ± 0.0013 s | 5.925e-05 ± 1.3e-05 s | 24.23x | 3.22x |
| 6 | U1 | 400 | 2.273e-05 ± 1.6e-05 s | 5.845e-06 ± 1.1e-05 s | 5.277e-05 ± 9.8e-06 s | 0.26x | 2.32x |
| 6 | U1+T(k=0) | 68 | 7.136e-05 ± 4.8e-05 s | 4.887e-05 ± 3.4e-05 s | 9.528e-05 ± 1.6e-05 s | 0.68x | 1.34x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 0.0002603 ± 0.00037 s | 9.942e-05 ± 4.4e-05 s | 0.0001445 ± 1.1e-05 s | 0.38x | 0.56x |
| 8 | U1 | 4900 | 0.0002825 ± 1.8e-05 s | 6.317e-06 ± 1.1e-05 s | 0.0001555 ± 8.9e-06 s | 0.02x | 0.55x |
| 8 | U1+T(k=0) | 618 | 0.0004697 ± 0.00018 s | 0.0001115 ± 4.2e-05 s | 0.0005359 ± 2.3e-05 s | 0.24x | 1.14x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.0009954 ± 0.00047 s | 0.000236 ± 4.1e-05 s | 0.0009155 ± 1.3e-05 s | 0.24x | 0.92x |
| 10 | U1 | 63504 | 0.003265 ± 0.00055 s | 6.962e-06 ± 1.1e-05 s | 0.001115 ± 4e-05 s | 0.00x | 0.34x |
| 10 | U1+T(k=0) | 6352 | 0.004668 ± 0.00078 s | 0.0003225 ± 4.6e-05 s | 0.006749 ± 4.4e-05 s | 0.07x | 1.45x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.006994 ± 0.00098 s | 0.0007344 ± 5.6e-05 s | 0.01162 ± 6e-05 s | 0.11x | 1.66x |
| 12 | U1 | 853776 | 0.02189 ± 0.0064 s | 7.593e-06 ± 1.2e-05 s | 0.0171 ± 6.4e-05 s | 0.00x | 0.78x |
| 12 | U1+T(k=0) | 71188 | 0.05087 ± 0.0036 s | 0.001558 ± 7.9e-05 s | 0.09407 ± 0.00028 s | 0.03x | 1.85x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.08788 ± 0.0041 s | 0.003605 ± 7.5e-05 s | 0.164 ± 0.00074 s | 0.04x | 1.87x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.391e-06 ± 9.9e-09 s | N/A (no decoupled API) | 2.352e-06 ± 1.1e-08 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 1.263e-05 ± 1.3e-05 s | 4.923e-06 ± 8.5e-06 s | 4.789e-05 ± 1.3e-05 s | 0.39x | 3.79x |
| 6 | U1+T(k=0) | 26 | 2.298e-05 ± 1.9e-05 s | 5.35e-05 ± 2.8e-05 s | 6.72e-05 ± 1.6e-05 s | 2.33x | 2.92x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 0.0001382 ± 3.9e-05 s | 9.526e-05 ± 3.6e-05 s | 7.116e-05 ± 1.2e-05 s | 0.69x | 0.52x |
| 8 | U1 | 1107 | 0.0002576 ± 5.5e-05 s | 6.902e-06 ± 8.8e-06 s | 8.551e-05 ± 1.1e-05 s | 0.03x | 0.33x |
| 8 | U1+T(k=0) | 142 | 0.0007083 ± 0.00071 s | 0.0002037 ± 2.7e-05 s | 0.0002218 ± 1.3e-05 s | 0.29x | 0.31x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0004194 ± 0.00063 s | 0.0003067 ± 3.9e-05 s | 0.0002595 ± 2.2e-05 s | 0.73x | 0.62x |
| 10 | U1 | 8953 | 0.0007732 ± 0.00041 s | 1.206e-05 ± 1e-05 s | 0.0003137 ± 1.7e-05 s | 0.02x | 0.41x |
| 10 | U1+T(k=0) | 902 | 0.0009211 ± 0.00033 s | 0.001588 ± 3.5e-05 s | 0.001629 ± 2e-05 s | 1.72x | 1.77x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.001283 ± 0.00034 s | 0.002022 ± 5e-05 s | 0.001915 ± 3.2e-05 s | 1.58x | 1.49x |
| 12 | U1 | 73789 | 0.003591 ± 0.00086 s | 3.382e-05 ± 1.4e-05 s | 0.002317 ± 2.5e-05 s | 0.01x | 0.65x |
| 12 | U1+T(k=0) | 6166 | 0.006329 ± 0.00075 s | 0.01508 ± 4.8e-05 s | 0.01539 ± 5.2e-05 s | 2.38x | 2.43x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.01098 ± 0.0035 s | 0.01788 ± 0.00023 s | 0.0181 ± 5.8e-05 s | 1.63x | 1.65x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.797e-06 ± 4.2e-09 s | N/A (no decoupled API) | 3.584e-07 ± 1.6e-09 s |

