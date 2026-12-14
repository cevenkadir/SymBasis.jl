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
| 8 | U1 | 70 | 7.429e-06 ± 1.1e-05 s | 4.397e-06 ± 7.8e-06 s | 2.291e-05 ± 1.1e-05 s | 0.59x | 3.08x |
| 8 | U1+T(k=0) | 10 | 1.181e-05 ± 1.6e-05 s | 0.0005041 ± 0.0015 s | 2.929e-05 ± 1.1e-05 s | 42.67x | 2.48x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 4.013e-05 ± 4.8e-05 s | 0.0004464 ± 0.0011 s | 2.978e-05 ± 8.8e-06 s | 11.12x | 0.74x |
| 10 | U1 | 252 | 1.557e-05 ± 1.5e-05 s | 4.257e-06 ± 7.3e-06 s | 2.227e-05 ± 9.7e-06 s | 0.27x | 1.43x |
| 10 | U1+T(k=0) | 26 | 4.795e-05 ± 6.9e-05 s | 0.0002119 ± 0.00051 s | 3.278e-05 ± 7.1e-06 s | 4.42x | 0.68x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0002005 ± 0.00031 s | 0.0001575 ± 8.8e-05 s | 4.199e-05 ± 1.1e-05 s | 0.79x | 0.21x |
| 12 | U1 | 924 | 3.285e-05 ± 1.7e-05 s | 4.302e-06 ± 7.4e-06 s | 2.679e-05 ± 5.1e-06 s | 0.13x | 0.82x |
| 12 | U1+T(k=0) | 80 | 0.0001174 ± 7.4e-05 s | 0.0001265 ± 3e-05 s | 6.326e-05 ± 8.7e-06 s | 1.08x | 0.54x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.0002204 ± 0.00022 s | 0.0002633 ± 4.5e-05 s | 9.103e-05 ± 1.5e-05 s | 1.19x | 0.41x |
| 14 | U1 | 3432 | 0.0004635 ± 0.00021 s | 4.879e-06 ± 7.1e-06 s | 4.569e-05 ± 5.8e-06 s | 0.01x | 0.10x |
| 14 | U1+T(k=0) | 246 | 0.0003157 ± 0.00039 s | 0.0003795 ± 3.1e-05 s | 0.0001737 ± 1.1e-05 s | 1.20x | 0.55x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0004621 ± 0.00038 s | 0.0005986 ± 3.8e-05 s | 0.0002675 ± 1.3e-05 s | 1.30x | 0.58x |
| 16 | U1 | 12870 | 0.0009878 ± 0.00022 s | 6.495e-06 ± 9.4e-06 s | 0.0001163 ± 6.8e-06 s | 0.01x | 0.12x |
| 16 | U1+T(k=0) | 810 | 0.0003602 ± 8.2e-05 s | 0.001427 ± 3.9e-05 s | 0.000593 ± 1e-05 s | 3.96x | 1.65x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.0006225 ± 7.7e-05 s | 0.001871 ± 3.7e-05 s | 0.0009515 ± 2e-05 s | 3.01x | 1.53x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.075e-07 ± 1.1e-09 s | N/A (no decoupled API) | 1.598e-07 ± 1.4e-09 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 7.478e-06 ± 1.1e-05 s | 4.553e-06 ± 8.3e-06 s | 2.881e-05 ± 9e-06 s | 0.61x | 3.85x |
| 8 | U1+T(k=0) | 9 | 1.139e-05 ± 1.6e-05 s | 4.386e-05 ± 2.5e-05 s | 3.669e-05 ± 8.5e-06 s | 3.85x | 3.22x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 0.0001186 ± 5.2e-05 s | 0.0002089 ± 0.00039 s | 3.895e-05 ± 7.2e-06 s | 1.76x | 0.33x |
| 10 | U1 | 252 | 1.514e-05 ± 1.4e-05 s | 4.294e-06 ± 7.5e-06 s | 2.957e-05 ± 7.8e-06 s | 0.28x | 1.95x |
| 10 | U1+T(k=0) | 26 | 0.0001509 ± 3.1e-05 s | 6.512e-05 ± 3.2e-05 s | 4.442e-05 ± 7.8e-06 s | 0.43x | 0.29x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0002334 ± 0.00023 s | 0.0001453 ± 4.3e-05 s | 5.192e-05 ± 6.3e-06 s | 0.62x | 0.22x |
| 12 | U1 | 924 | 3.177e-05 ± 1.7e-05 s | 4.295e-06 ± 8e-06 s | 3.55e-05 ± 5.8e-06 s | 0.14x | 1.12x |
| 12 | U1+T(k=0) | 76 | 0.0001337 ± 4.2e-05 s | 0.000141 ± 3.2e-05 s | 7.727e-05 ± 8.2e-06 s | 1.05x | 0.58x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 0.0002631 ± 0.00025 s | 0.0003313 ± 0.00012 s | 0.0001098 ± 8.8e-06 s | 1.26x | 0.42x |
| 14 | U1 | 3432 | 0.0003225 ± 9.8e-05 s | 5.138e-06 ± 7.5e-06 s | 4.621e-05 ± 1e-05 s | 0.02x | 0.14x |
| 14 | U1+T(k=0) | 246 | 0.000316 ± 0.00031 s | 0.0004503 ± 3.7e-05 s | 0.0001675 ± 1e-05 s | 1.43x | 0.53x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0002945 ± 0.00029 s | 0.0009358 ± 0.00091 s | 0.0002613 ± 9.3e-06 s | 3.18x | 0.89x |
| 16 | U1 | 12870 | 0.000639 ± 0.00014 s | 6.522e-06 ± 9.1e-06 s | 0.0001085 ± 6.9e-06 s | 0.01x | 0.17x |
| 16 | U1+T(k=0) | 809 | 0.0003484 ± 4.1e-05 s | 0.001791 ± 3.1e-05 s | 0.0005696 ± 9.9e-06 s | 5.14x | 1.63x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0006607 ± 0.00027 s | 0.002182 ± 4.4e-05 s | 0.0009349 ± 8.5e-06 s | 3.30x | 1.41x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.584e-07 ± 1.1e-09 s | N/A (no decoupled API) | 1.519e-06 ± 7.9e-08 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 7.809e-06 ± 1.1e-05 s | 6.024e-06 ± 1.1e-05 s | 3.398e-05 ± 1e-05 s | 0.77x | 4.35x |
| 4 | U1+T(k=0) | 10 | 1.096e-05 ± 1.5e-05 s | 3.17e-05 ± 3.6e-05 s | 4.251e-05 ± 1.2e-05 s | 2.89x | 3.88x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.244e-05 ± 1.6e-05 s | 5.346e-05 ± 4.1e-05 s | 4.603e-05 ± 9.3e-06 s | 4.30x | 3.70x |
| 6 | U1 | 400 | 2.57e-05 ± 1.7e-05 s | 5.394e-06 ± 1e-05 s | 3.876e-05 ± 6.1e-06 s | 0.21x | 1.51x |
| 6 | U1+T(k=0) | 68 | 5.271e-05 ± 3.2e-05 s | 4.204e-05 ± 3.3e-05 s | 7.324e-05 ± 8.8e-06 s | 0.80x | 1.39x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 7.201e-05 ± 3.3e-05 s | 8.094e-05 ± 4.1e-05 s | 0.0001121 ± 9.8e-06 s | 1.12x | 1.56x |
| 8 | U1 | 4900 | 0.0006155 ± 0.00038 s | 5.822e-06 ± 1.1e-05 s | 0.000121 ± 6.5e-06 s | 0.01x | 0.20x |
| 8 | U1+T(k=0) | 618 | 0.0005047 ± 0.0003 s | 9.094e-05 ± 3e-05 s | 0.0004264 ± 2e-05 s | 0.18x | 0.84x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.000656 ± 0.0003 s | 0.0001884 ± 4.4e-05 s | 0.0007119 ± 1.3e-05 s | 0.29x | 1.09x |
| 10 | U1 | 63504 | 0.006265 ± 0.0013 s | 6.262e-06 ± 1.1e-05 s | 0.0008658 ± 2.6e-05 s | 0.00x | 0.14x |
| 10 | U1+T(k=0) | 6352 | 0.003676 ± 0.00049 s | 0.0006197 ± 0.0012 s | 0.005241 ± 2.5e-05 s | 0.17x | 1.43x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.006781 ± 0.002 s | 0.0005733 ± 5e-05 s | 0.009061 ± 4.2e-05 s | 0.08x | 1.34x |
| 12 | U1 | 853776 | 0.09012 ± 0.013 s | 6.592e-06 ± 1e-05 s | 0.01395 ± 0.00011 s | 0.00x | 0.15x |
| 12 | U1+T(k=0) | 71188 | 0.04253 ± 0.0037 s | 0.00196 ± 0.0024 s | 0.07335 ± 0.00021 s | 0.05x | 1.72x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.07298 ± 0.0054 s | 0.003129 ± 0.0011 s | 0.1262 ± 0.00071 s | 0.04x | 1.73x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.079e-06 ± 4e-09 s | N/A (no decoupled API) | 1.834e-06 ± 3.8e-08 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 1.404e-05 ± 1.4e-05 s | 4.671e-06 ± 8.3e-06 s | 3.469e-05 ± 9.5e-06 s | 0.33x | 2.47x |
| 6 | U1+T(k=0) | 26 | 1.943e-05 ± 1.9e-05 s | 4.629e-05 ± 2.6e-05 s | 4.785e-05 ± 9e-06 s | 2.38x | 2.46x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 4.617e-05 ± 3.3e-05 s | 8.13e-05 ± 3.4e-05 s | 5.496e-05 ± 9.4e-06 s | 1.76x | 1.19x |
| 8 | U1 | 1107 | 9.455e-05 ± 3.4e-05 s | 7.915e-06 ± 1.3e-05 s | 6.482e-05 ± 8.1e-06 s | 0.08x | 0.69x |
| 8 | U1+T(k=0) | 142 | 0.0001458 ± 5e-05 s | 0.0001612 ± 2.7e-05 s | 0.0001679 ± 1.2e-05 s | 1.11x | 1.15x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0005635 ± 0.00051 s | 0.0002445 ± 4e-05 s | 0.0001981 ± 1.4e-05 s | 0.43x | 0.35x |
| 10 | U1 | 8953 | 0.0006579 ± 0.00023 s | 1.041e-05 ± 1.1e-05 s | 0.0002408 ± 1.1e-05 s | 0.02x | 0.37x |
| 10 | U1+T(k=0) | 902 | 0.0006772 ± 8.1e-05 s | 0.00124 ± 3.9e-05 s | 0.00125 ± 1.8e-05 s | 1.83x | 1.85x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.00103 ± 0.00016 s | 0.001577 ± 4.4e-05 s | 0.001478 ± 2.4e-05 s | 1.53x | 1.43x |
| 12 | U1 | 73789 | 0.005857 ± 0.00083 s | 2.396e-05 ± 1.2e-05 s | 0.001783 ± 1.8e-05 s | 0.00x | 0.30x |
| 12 | U1+T(k=0) | 6166 | 0.004753 ± 0.00033 s | 0.01197 ± 0.00045 s | 0.01179 ± 2.4e-05 s | 2.52x | 2.48x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.007998 ± 0.00085 s | 0.01403 ± 0.00029 s | 0.01406 ± 6.1e-05 s | 1.75x | 1.76x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.388e-06 ± 2.6e-09 s | N/A (no decoupled API) | 2.792e-07 ± 4.5e-09 s |

