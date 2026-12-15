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
| 8 | U1 | 70 | 8.327e-06 ± 9.2e-06 s | 3.707e-06 ± 6e-06 s | 3.018e-05 ± 1.4e-05 s | 0.45x | 3.62x |
| 8 | U1+T(k=0) | 10 | 1.412e-05 ± 1.5e-05 s | 5.081e-05 ± 2.6e-05 s | 3.373e-05 ± 7.5e-06 s | 3.60x | 2.39x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 0.0001274 ± 0.00013 s | 0.0004938 ± 0.0012 s | 3.818e-05 ± 6.9e-06 s | 3.88x | 0.30x |
| 10 | U1 | 252 | 1.826e-05 ± 1.4e-05 s | 5.724e-06 ± 8.4e-06 s | 2.831e-05 ± 6.6e-06 s | 0.31x | 1.55x |
| 10 | U1+T(k=0) | 26 | 0.0003108 ± 0.00028 s | 8.431e-05 ± 7.4e-05 s | 4.208e-05 ± 6.8e-06 s | 0.27x | 0.14x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 7.381e-05 ± 4.5e-05 s | 0.0001848 ± 4e-05 s | 5.155e-05 ± 5.5e-06 s | 2.50x | 0.70x |
| 12 | U1 | 924 | 4.087e-05 ± 1.8e-05 s | 3.699e-06 ± 5.3e-06 s | 3.499e-05 ± 5.6e-06 s | 0.09x | 0.86x |
| 12 | U1+T(k=0) | 80 | 0.0003598 ± 0.00074 s | 0.0001607 ± 2.8e-05 s | 7.645e-05 ± 6.1e-06 s | 0.45x | 0.21x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.000273 ± 0.00023 s | 0.001113 ± 0.0025 s | 0.0001026 ± 8.7e-06 s | 4.08x | 0.38x |
| 14 | U1 | 3432 | 0.0004267 ± 0.00018 s | 4.791e-06 ± 5.6e-06 s | 5.438e-05 ± 6.2e-06 s | 0.01x | 0.13x |
| 14 | U1+T(k=0) | 246 | 0.0002333 ± 4.6e-05 s | 0.0004884 ± 2.4e-05 s | 0.0001948 ± 7e-06 s | 2.09x | 0.84x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0002808 ± 3.8e-05 s | 0.0007913 ± 6.1e-05 s | 0.0002883 ± 8.4e-06 s | 2.82x | 1.03x |
| 16 | U1 | 12870 | 0.001068 ± 0.00018 s | 6.793e-06 ± 7.7e-06 s | 0.0001268 ± 7.3e-06 s | 0.01x | 0.12x |
| 16 | U1+T(k=0) | 810 | 0.0006283 ± 0.00042 s | 0.001839 ± 5.6e-05 s | 0.0006455 ± 1.3e-05 s | 2.93x | 1.03x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.0009001 ± 0.00044 s | 0.002467 ± 5.9e-05 s | 0.001011 ± 1.2e-05 s | 2.74x | 1.12x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.733e-07 ± 6.4e-08 s | N/A (no decoupled API) | 2.048e-07 ± 1.2e-08 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 8.747e-06 ± 8.8e-06 s | 3.746e-06 ± 5.5e-06 s | 3.972e-05 ± 9.3e-06 s | 0.43x | 4.54x |
| 8 | U1+T(k=0) | 9 | 1.8e-05 ± 2.4e-05 s | 5.123e-05 ± 2.4e-05 s | 4.552e-05 ± 5.4e-06 s | 2.85x | 2.53x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 4.663e-05 ± 4.7e-05 s | 0.0004378 ± 0.001 s | 5.249e-05 ± 5.5e-06 s | 9.39x | 1.13x |
| 10 | U1 | 252 | 1.925e-05 ± 1.4e-05 s | 3.709e-06 ± 5.2e-06 s | 3.926e-05 ± 6.4e-06 s | 0.19x | 2.04x |
| 10 | U1+T(k=0) | 26 | 0.0001749 ± 0.00025 s | 7.627e-05 ± 2.9e-05 s | 5.853e-05 ± 5.3e-06 s | 0.44x | 0.33x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0002353 ± 0.00031 s | 0.000182 ± 3.7e-05 s | 6.951e-05 ± 5.9e-06 s | 0.77x | 0.30x |
| 12 | U1 | 924 | 3.747e-05 ± 1.7e-05 s | 3.664e-06 ± 5e-06 s | 3.411e-05 ± 5e-06 s | 0.10x | 0.91x |
| 12 | U1+T(k=0) | 76 | 8.043e-05 ± 4.9e-05 s | 0.0001936 ± 2.7e-05 s | 7.456e-05 ± 5.7e-06 s | 2.41x | 0.93x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 0.0002915 ± 0.0004 s | 0.000368 ± 5.7e-05 s | 0.0001023 ± 6.1e-06 s | 1.26x | 0.35x |
| 14 | U1 | 3432 | 0.00049 ± 0.00019 s | 4.65e-06 ± 4.8e-06 s | 5.239e-05 ± 5.8e-06 s | 0.01x | 0.11x |
| 14 | U1+T(k=0) | 246 | 0.000785 ± 0.00076 s | 0.0006103 ± 3.1e-05 s | 0.0001934 ± 7.5e-06 s | 0.78x | 0.25x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0004795 ± 0.0003 s | 0.0009446 ± 0.0001 s | 0.0002824 ± 8e-06 s | 1.97x | 0.59x |
| 16 | U1 | 12870 | 0.00108 ± 0.00053 s | 6.27e-06 ± 6e-06 s | 0.0001244 ± 1e-05 s | 0.01x | 0.12x |
| 16 | U1+T(k=0) | 809 | 0.000654 ± 0.00033 s | 0.002384 ± 4e-05 s | 0.0006497 ± 9e-06 s | 3.64x | 0.99x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0009392 ± 0.00056 s | 0.002921 ± 7.5e-05 s | 0.00102 ± 2.7e-05 s | 3.11x | 1.09x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.891e-07 ± 4.7e-09 s | N/A (no decoupled API) | 2.193e-06 ± 2e-08 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 8.835e-06 ± 9.2e-06 s | 5.108e-06 ± 7.7e-06 s | 4.528e-05 ± 1.1e-05 s | 0.58x | 5.13x |
| 4 | U1+T(k=0) | 10 | 1.224e-05 ± 1.3e-05 s | 3.054e-05 ± 2.7e-05 s | 5.39e-05 ± 7.4e-06 s | 2.49x | 4.40x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.269e-05 ± 1.4e-05 s | 6.691e-05 ± 6.7e-05 s | 6.03e-05 ± 6.3e-06 s | 5.27x | 4.75x |
| 6 | U1 | 400 | 2.836e-05 ± 1.5e-05 s | 4.831e-06 ± 7.2e-06 s | 5.145e-05 ± 5.1e-06 s | 0.17x | 1.81x |
| 6 | U1+T(k=0) | 68 | 7.338e-05 ± 3.5e-05 s | 4.758e-05 ± 2.9e-05 s | 9.531e-05 ± 1.3e-05 s | 0.65x | 1.30x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 9.027e-05 ± 3.1e-05 s | 9.876e-05 ± 4.4e-05 s | 0.0001078 ± 7.7e-06 s | 1.09x | 1.19x |
| 8 | U1 | 4900 | 0.0005581 ± 9.8e-05 s | 4.925e-06 ± 7.2e-06 s | 0.0001032 ± 6.2e-06 s | 0.01x | 0.18x |
| 8 | U1+T(k=0) | 618 | 0.0006404 ± 0.00033 s | 0.0001116 ± 3e-05 s | 0.0004755 ± 8.6e-06 s | 0.17x | 0.74x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.0006028 ± 6.8e-05 s | 0.0002407 ± 3.8e-05 s | 0.0008398 ± 5.8e-06 s | 0.40x | 1.39x |
| 10 | U1 | 63504 | 0.005618 ± 0.00068 s | 5.08e-06 ± 7.4e-06 s | 0.0009242 ± 3.8e-05 s | 0.00x | 0.16x |
| 10 | U1+T(k=0) | 6352 | 0.005151 ± 0.00068 s | 0.001018 ± 0.0022 s | 0.005925 ± 1.4e-05 s | 0.20x | 1.15x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.007446 ± 0.0005 s | 0.0008341 ± 0.0001 s | 0.01055 ± 3.6e-05 s | 0.11x | 1.42x |
| 12 | U1 | 853776 | 0.08096 ± 0.004 s | 8.177e-06 ± 8.3e-06 s | 0.01392 ± 0.0002 s | 0.00x | 0.17x |
| 12 | U1+T(k=0) | 71188 | 0.06262 ± 0.0029 s | 0.002236 ± 5.9e-05 s | 0.08233 ± 0.00028 s | 0.04x | 1.31x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.1043 ± 0.0037 s | 0.004943 ± 8.4e-05 s | 0.1479 ± 0.0035 s | 0.05x | 1.42x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.471e-06 ± 1.1e-08 s | N/A (no decoupled API) | 2.648e-06 ± 2.2e-09 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 1.69e-05 ± 1.7e-05 s | 4.198e-06 ± 6.3e-06 s | 4.571e-05 ± 1e-05 s | 0.25x | 2.70x |
| 6 | U1+T(k=0) | 26 | 2.167e-05 ± 1.8e-05 s | 5.897e-05 ± 2.1e-05 s | 6.597e-05 ± 8.4e-06 s | 2.72x | 3.04x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 5.056e-05 ± 3.9e-05 s | 0.0001015 ± 3.7e-05 s | 7.556e-05 ± 6e-06 s | 2.01x | 1.49x |
| 8 | U1 | 1107 | 0.0001616 ± 5.2e-05 s | 5.656e-06 ± 4.9e-06 s | 8.856e-05 ± 5.8e-06 s | 0.04x | 0.55x |
| 8 | U1+T(k=0) | 142 | 0.0002755 ± 0.00036 s | 0.0006367 ± 0.0012 s | 0.0001862 ± 1.5e-05 s | 2.31x | 0.68x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0003703 ± 0.00032 s | 0.0003761 ± 3.4e-05 s | 0.0002168 ± 9.1e-06 s | 1.02x | 0.59x |
| 10 | U1 | 8953 | 0.0009509 ± 0.00043 s | 1.239e-05 ± 7.8e-06 s | 0.0002973 ± 6.4e-06 s | 0.01x | 0.31x |
| 10 | U1+T(k=0) | 902 | 0.000787 ± 6.6e-05 s | 0.002097 ± 3.2e-05 s | 0.001475 ± 1.2e-05 s | 2.66x | 1.87x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.001338 ± 0.00031 s | 0.002618 ± 3.3e-05 s | 0.001779 ± 1e-05 s | 1.96x | 1.33x |
| 12 | U1 | 73789 | 0.006067 ± 0.00066 s | 3.529e-05 ± 1e-05 s | 0.002244 ± 2.8e-05 s | 0.01x | 0.37x |
| 12 | U1+T(k=0) | 6166 | 0.006554 ± 0.00052 s | 0.01894 ± 0.00067 s | 0.01387 ± 1.8e-05 s | 2.89x | 2.12x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.01055 ± 0.00052 s | 0.02098 ± 0.00066 s | 0.01702 ± 0.00016 s | 1.99x | 1.61x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.834e-06 ± 5.2e-09 s | N/A (no decoupled API) | 3.264e-07 ± 7.7e-09 s |

