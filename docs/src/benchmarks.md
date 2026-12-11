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
| 8 | U1 | 70 | 5.332e-06 ± 1.1e-05 s | 4.307e-06 ± 9.1e-06 s | 1.863e-05 ± 9.5e-06 s | 0.81x | 3.49x |
| 8 | U1+T(k=0) | 10 | 9.935e-06 ± 1.5e-05 s | 4.397e-05 ± 3e-05 s | 2.371e-05 ± 8.4e-06 s | 4.43x | 2.39x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 7.287e-05 ± 5e-05 s | 8.273e-05 ± 4.2e-05 s | 2.384e-05 ± 4.8e-06 s | 1.14x | 0.33x |
| 10 | U1 | 252 | 7.955e-06 ± 1.3e-05 s | 4.025e-06 ± 7.5e-06 s | 1.574e-05 ± 2.7e-06 s | 0.51x | 1.98x |
| 10 | U1+T(k=0) | 26 | 6.919e-05 ± 5.8e-05 s | 6.238e-05 ± 2.9e-05 s | 2.741e-05 ± 4e-06 s | 0.90x | 0.40x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 3.974e-05 ± 3.3e-05 s | 0.0001307 ± 4.7e-05 s | 3.398e-05 ± 3.2e-06 s | 3.29x | 0.85x |
| 12 | U1 | 924 | 1.331e-05 ± 1.3e-05 s | 4.094e-06 ± 8.2e-06 s | 2.115e-05 ± 4e-06 s | 0.31x | 1.59x |
| 12 | U1+T(k=0) | 80 | 5.021e-05 ± 3.3e-05 s | 0.0001165 ± 2.8e-05 s | 5.595e-05 ± 5.3e-06 s | 2.32x | 1.11x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.0001726 ± 6.5e-05 s | 0.0002315 ± 5.4e-05 s | 8.169e-05 ± 6e-06 s | 1.34x | 0.47x |
| 14 | U1 | 3432 | 0.0003872 ± 0.00078 s | 4.684e-06 ± 7.6e-06 s | 3.373e-05 ± 3.1e-06 s | 0.01x | 0.09x |
| 14 | U1+T(k=0) | 246 | 0.000657 ± 0.00082 s | 0.0003056 ± 3.6e-05 s | 0.0001583 ± 7.6e-06 s | 0.47x | 0.24x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0005668 ± 0.00065 s | 0.000477 ± 5.1e-05 s | 0.000247 ± 9.1e-06 s | 0.84x | 0.44x |
| 16 | U1 | 12870 | 0.0005512 ± 0.00051 s | 6.125e-06 ± 9.9e-06 s | 8.378e-05 ± 4.5e-06 s | 0.01x | 0.15x |
| 16 | U1+T(k=0) | 810 | 0.0007892 ± 0.00051 s | 0.001089 ± 3.9e-05 s | 0.000551 ± 8.5e-06 s | 1.38x | 0.70x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.00094 ± 0.00081 s | 0.001402 ± 6.2e-05 s | 0.0008839 ± 6.2e-06 s | 1.49x | 0.94x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 9.186e-08 ± 5.6e-09 s | N/A (no decoupled API) | 1.67e-07 ± 2e-09 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 5.03e-06 ± 1e-05 s | 4.026e-06 ± 7.7e-06 s | 2.034e-05 ± 6.8e-06 s | 0.80x | 4.04x |
| 8 | U1+T(k=0) | 9 | 9.436e-06 ± 1.4e-05 s | 4.065e-05 ± 2.9e-05 s | 2.55e-05 ± 4.1e-06 s | 4.31x | 2.70x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 0.000316 ± 0.00064 s | 7.525e-05 ± 4.4e-05 s | 2.824e-05 ± 6.6e-06 s | 0.24x | 0.09x |
| 10 | U1 | 252 | 7.624e-06 ± 1.1e-05 s | 4.215e-06 ± 8.2e-06 s | 1.948e-05 ± 2.7e-06 s | 0.55x | 2.56x |
| 10 | U1+T(k=0) | 26 | 3.311e-05 ± 3.2e-05 s | 6.103e-05 ± 2.7e-05 s | 3.569e-05 ± 1.2e-05 s | 1.84x | 1.08x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 3.909e-05 ± 2.8e-05 s | 0.0001258 ± 4.2e-05 s | 3.8e-05 ± 3.3e-06 s | 3.22x | 0.97x |
| 12 | U1 | 924 | 1.364e-05 ± 1.4e-05 s | 4.219e-06 ± 8.1e-06 s | 2.538e-05 ± 4.2e-06 s | 0.31x | 1.86x |
| 12 | U1+T(k=0) | 76 | 0.000362 ± 0.00068 s | 0.0001386 ± 3.5e-05 s | 6.079e-05 ± 3.7e-06 s | 0.38x | 0.17x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 0.0005814 ± 0.00083 s | 0.0002572 ± 6.9e-05 s | 8.171e-05 ± 6.9e-06 s | 0.44x | 0.14x |
| 14 | U1 | 3432 | 0.0007944 ± 0.00071 s | 5.829e-06 ± 1e-05 s | 3.372e-05 ± 2.4e-06 s | 0.01x | 0.04x |
| 14 | U1+T(k=0) | 246 | 0.0002299 ± 0.00034 s | 0.0004006 ± 3.3e-05 s | 0.0001583 ± 7.9e-06 s | 1.74x | 0.69x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.000187 ± 4.8e-05 s | 0.000563 ± 4.6e-05 s | 0.0002462 ± 9e-06 s | 3.01x | 1.32x |
| 16 | U1 | 12870 | 0.000469 ± 0.0004 s | 6.347e-06 ± 1e-05 s | 8.477e-05 ± 4.4e-06 s | 0.01x | 0.18x |
| 16 | U1+T(k=0) | 809 | 0.000337 ± 1.6e-05 s | 0.001547 ± 4e-05 s | 0.0005485 ± 8.9e-06 s | 4.59x | 1.63x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0005546 ± 0.00025 s | 0.001862 ± 6.6e-05 s | 0.0008859 ± 1.3e-05 s | 3.36x | 1.60x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.288e-07 ± 4e-09 s | N/A (no decoupled API) | 1.548e-06 ± 1.9e-08 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 6.298e-06 ± 1.2e-05 s | 5.505e-06 ± 1.1e-05 s | 2.417e-05 ± 8.3e-06 s | 0.87x | 3.84x |
| 4 | U1+T(k=0) | 10 | 9.212e-06 ± 1.5e-05 s | 2.871e-05 ± 3.4e-05 s | 2.987e-05 ± 8.6e-06 s | 3.12x | 3.24x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.053e-05 ± 1.4e-05 s | 4.785e-05 ± 4.6e-05 s | 3.209e-05 ± 5.6e-06 s | 4.54x | 3.05x |
| 6 | U1 | 400 | 1.621e-05 ± 1.4e-05 s | 4.965e-06 ± 9.7e-06 s | 2.894e-05 ± 8.4e-06 s | 0.31x | 1.79x |
| 6 | U1+T(k=0) | 68 | 4.975e-05 ± 4.7e-05 s | 0.0003625 ± 0.0011 s | 5.585e-05 ± 4.7e-06 s | 7.29x | 1.12x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 6.866e-05 ± 6.3e-05 s | 0.0004654 ± 0.0013 s | 8.346e-05 ± 5.6e-06 s | 6.78x | 1.22x |
| 8 | U1 | 4900 | 0.0005436 ± 0.00084 s | 5.766e-06 ± 1.1e-05 s | 8.034e-05 ± 5e-06 s | 0.01x | 0.15x |
| 8 | U1+T(k=0) | 618 | 0.0002791 ± 5.2e-05 s | 7.554e-05 ± 3.4e-05 s | 0.0004049 ± 1.2e-05 s | 0.27x | 1.45x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.0003944 ± 5.5e-05 s | 0.0001495 ± 5.3e-05 s | 0.0006966 ± 1e-05 s | 0.38x | 1.77x |
| 10 | U1 | 63504 | 0.002353 ± 0.00045 s | 6.566e-06 ± 1.2e-05 s | 0.0007869 ± 3.7e-05 s | 0.00x | 0.33x |
| 10 | U1+T(k=0) | 6352 | 0.003407 ± 0.00031 s | 0.0005505 ± 0.0012 s | 0.005177 ± 1.4e-05 s | 0.16x | 1.52x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.005376 ± 0.00078 s | 0.0004121 ± 6e-05 s | 0.008858 ± 3.3e-05 s | 0.08x | 1.65x |
| 12 | U1 | 853776 | 0.01802 ± 0.0027 s | 6.481e-06 ± 1.1e-05 s | 0.01204 ± 0.00017 s | 0.00x | 0.67x |
| 12 | U1+T(k=0) | 71188 | 0.03829 ± 0.0033 s | 0.001454 ± 7.7e-05 s | 0.07233 ± 0.00031 s | 0.04x | 1.89x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.06698 ± 0.0047 s | 0.003257 ± 6.7e-05 s | 0.125 ± 0.00025 s | 0.05x | 1.87x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.202e-06 ± 3.5e-08 s | N/A (no decoupled API) | 1.89e-06 ± 2e-08 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 8.535e-06 ± 1.2e-05 s | 4.226e-06 ± 8.5e-06 s | 2.946e-05 ± 9.1e-06 s | 0.50x | 3.45x |
| 6 | U1+T(k=0) | 26 | 1.825e-05 ± 1.7e-05 s | 4.631e-05 ± 3.2e-05 s | 3.803e-05 ± 6.2e-06 s | 2.54x | 2.08x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 0.0001157 ± 6.8e-05 s | 7.355e-05 ± 4.3e-05 s | 4.734e-05 ± 1.5e-05 s | 0.64x | 0.41x |
| 8 | U1 | 1107 | 0.0001688 ± 8.6e-05 s | 6.567e-06 ± 9.4e-06 s | 5.505e-05 ± 5.3e-06 s | 0.04x | 0.33x |
| 8 | U1+T(k=0) | 142 | 0.0005627 ± 0.00082 s | 0.0009443 ± 0.0025 s | 0.0001509 ± 1.4e-05 s | 1.68x | 0.27x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0002752 ± 0.00025 s | 0.0002217 ± 4.4e-05 s | 0.0001836 ± 5.4e-06 s | 0.81x | 0.67x |
| 10 | U1 | 8953 | 0.0005503 ± 0.00049 s | 1.304e-05 ± 1.7e-05 s | 0.0002315 ± 1.1e-05 s | 0.02x | 0.42x |
| 10 | U1+T(k=0) | 902 | 0.000768 ± 0.00049 s | 0.00114 ± 3.2e-05 s | 0.001267 ± 4.2e-05 s | 1.48x | 1.65x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.001296 ± 0.00065 s | 0.001402 ± 5.1e-05 s | 0.00163 ± 3.4e-05 s | 1.08x | 1.26x |
| 12 | U1 | 73789 | 0.002303 ± 0.00037 s | 2.658e-05 ± 1.2e-05 s | 0.001769 ± 1e-05 s | 0.01x | 0.77x |
| 12 | U1+T(k=0) | 6166 | 0.004979 ± 0.00081 s | 0.01061 ± 3.2e-05 s | 0.01226 ± 6.2e-05 s | 2.13x | 2.46x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.00797 ± 0.00093 s | 0.01217 ± 4.9e-05 s | 0.01594 ± 4.9e-05 s | 1.53x | 2.00x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.516e-06 ± 3.6e-09 s | N/A (no decoupled API) | 3.01e-07 ± 1.3e-09 s |

