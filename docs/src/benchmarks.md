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
| 8 | U1 | 70 | 4.119e-06 ± 5.9e-06 s | 3.245e-06 ± 7e-06 s | 2.165e-05 ± 1.2e-05 s | 0.79x | 5.26x |
| 8 | U1+T(k=0) | 10 | 8.27e-06 ± 1.2e-05 s | 5.911e-05 ± 8.9e-05 s | 2.319e-05 ± 5.5e-06 s | 7.15x | 2.80x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 0.0003535 ± 0.00072 s | 0.001571 ± 0.0048 s | 2.659e-05 ± 7.3e-06 s | 4.45x | 0.08x |
| 10 | U1 | 252 | 9.176e-06 ± 6.5e-06 s | 2.709e-06 ± 5.2e-06 s | 1.62e-05 ± 3e-06 s | 0.30x | 1.77x |
| 10 | U1+T(k=0) | 26 | 0.0004755 ± 0.00068 s | 0.001224 ± 0.0037 s | 2.677e-05 ± 3.2e-06 s | 2.57x | 0.06x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0002651 ± 0.00036 s | 0.0001258 ± 3.6e-05 s | 3.519e-05 ± 5.6e-06 s | 0.47x | 0.13x |
| 12 | U1 | 924 | 2.546e-05 ± 1.1e-05 s | 3.976e-06 ± 8e-06 s | 2.092e-05 ± 2.9e-06 s | 0.16x | 0.82x |
| 12 | U1+T(k=0) | 80 | 0.000519 ± 0.0007 s | 0.0001196 ± 3.6e-05 s | 5.683e-05 ± 9.8e-06 s | 0.23x | 0.11x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.0003837 ± 0.00052 s | 0.0002253 ± 5.2e-05 s | 8.098e-05 ± 6.6e-06 s | 0.59x | 0.21x |
| 14 | U1 | 3432 | 0.0006059 ± 0.0008 s | 4.769e-06 ± 7.7e-06 s | 3.545e-05 ± 5.2e-06 s | 0.01x | 0.06x |
| 14 | U1+T(k=0) | 246 | 9.962e-05 ± 2.7e-05 s | 0.0002979 ± 3e-05 s | 0.0001607 ± 7.4e-06 s | 2.99x | 1.61x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0002895 ± 0.00024 s | 0.0004846 ± 4.8e-05 s | 0.0002459 ± 6.7e-06 s | 1.67x | 0.85x |
| 16 | U1 | 12870 | 0.0007005 ± 0.00045 s | 6.095e-06 ± 9.4e-06 s | 8.245e-05 ± 4e-06 s | 0.01x | 0.12x |
| 16 | U1+T(k=0) | 810 | 0.0003573 ± 0.0002 s | 0.001358 ± 0.00057 s | 0.0005494 ± 7.6e-06 s | 3.80x | 1.54x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.0006685 ± 0.00044 s | 0.002061 ± 0.0022 s | 0.0008828 ± 4.7e-06 s | 3.08x | 1.32x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 8.901e-08 ± 3.4e-09 s | N/A (no decoupled API) | 1.66e-07 ± 1.2e-09 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 4.5e-06 ± 6.5e-06 s | 3.278e-06 ± 7.1e-06 s | 2.207e-05 ± 8.4e-06 s | 0.73x | 4.91x |
| 8 | U1+T(k=0) | 9 | 7.724e-06 ± 1.1e-05 s | 3.698e-05 ± 2.9e-05 s | 2.645e-05 ± 4.5e-06 s | 4.79x | 3.42x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 2.759e-05 ± 3.5e-05 s | 8.113e-05 ± 3.4e-05 s | 2.955e-05 ± 5.3e-06 s | 2.94x | 1.07x |
| 10 | U1 | 252 | 1.037e-05 ± 8.9e-06 s | 4.302e-06 ± 8.8e-06 s | 1.964e-05 ± 2.7e-06 s | 0.41x | 1.89x |
| 10 | U1+T(k=0) | 26 | 4.411e-05 ± 5.9e-05 s | 0.0003849 ± 0.0011 s | 3.107e-05 ± 2.5e-06 s | 8.72x | 0.70x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0001403 ± 0.0003 s | 0.0001577 ± 0.00011 s | 3.766e-05 ± 3.2e-06 s | 1.12x | 0.27x |
| 12 | U1 | 924 | 2.698e-05 ± 1.2e-05 s | 4.012e-06 ± 7.8e-06 s | 2.457e-05 ± 2.6e-06 s | 0.15x | 0.91x |
| 12 | U1+T(k=0) | 76 | 0.0002451 ± 0.00023 s | 0.0001321 ± 2.9e-05 s | 5.956e-05 ± 3e-06 s | 0.54x | 0.24x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 0.0002399 ± 0.00028 s | 0.0002369 ± 4e-05 s | 8.102e-05 ± 8.4e-06 s | 0.99x | 0.34x |
| 14 | U1 | 3432 | 0.0001618 ± 2.1e-05 s | 4.296e-06 ± 6.7e-06 s | 3.513e-05 ± 6.5e-06 s | 0.03x | 0.22x |
| 14 | U1+T(k=0) | 246 | 9.935e-05 ± 2.8e-05 s | 0.0003889 ± 2.9e-05 s | 0.0001584 ± 5.3e-06 s | 3.91x | 1.59x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0001749 ± 0.00019 s | 0.0005581 ± 4.2e-05 s | 0.0002404 ± 5.7e-06 s | 3.19x | 1.37x |
| 16 | U1 | 12870 | 0.0005347 ± 6e-05 s | 5.979e-06 ± 8.9e-06 s | 8.342e-05 ± 5.1e-06 s | 0.01x | 0.16x |
| 16 | U1+T(k=0) | 809 | 0.0004168 ± 0.00023 s | 0.001474 ± 3.5e-05 s | 0.0005506 ± 8e-06 s | 3.54x | 1.32x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0008803 ± 0.0006 s | 0.001751 ± 4.7e-05 s | 0.0008816 ± 6.1e-06 s | 1.99x | 1.00x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.275e-07 ± 1.7e-09 s | N/A (no decoupled API) | 1.554e-06 ± 3.4e-08 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 4.902e-06 ± 7e-06 s | 5.168e-06 ± 1.1e-05 s | 2.671e-05 ± 1.3e-05 s | 1.05x | 5.45x |
| 4 | U1+T(k=0) | 10 | 7.784e-06 ± 1.2e-05 s | 2.662e-05 ± 3.3e-05 s | 2.856e-05 ± 7e-06 s | 3.42x | 3.67x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 9.654e-06 ± 1.4e-05 s | 4.723e-05 ± 4.1e-05 s | 3.133e-05 ± 5.2e-06 s | 4.89x | 3.25x |
| 6 | U1 | 400 | 2.098e-05 ± 1.2e-05 s | 5.31e-06 ± 1e-05 s | 2.679e-05 ± 3.3e-06 s | 0.25x | 1.28x |
| 6 | U1+T(k=0) | 68 | 5.143e-05 ± 4.6e-05 s | 3.702e-05 ± 3.3e-05 s | 6.055e-05 ± 1.5e-05 s | 0.72x | 1.18x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 0.0003568 ± 0.00041 s | 7.011e-05 ± 4.9e-05 s | 8.432e-05 ± 7.8e-06 s | 0.20x | 0.24x |
| 8 | U1 | 4900 | 0.0002802 ± 3.5e-05 s | 5.755e-06 ± 1.1e-05 s | 8.216e-05 ± 7.7e-06 s | 0.02x | 0.29x |
| 8 | U1+T(k=0) | 618 | 0.0003109 ± 6.8e-05 s | 7.756e-05 ± 4.6e-05 s | 0.0004087 ± 7.4e-06 s | 0.25x | 1.31x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.000431 ± 5.9e-05 s | 0.0001471 ± 4.6e-05 s | 0.0006939 ± 9.6e-06 s | 0.34x | 1.61x |
| 10 | U1 | 63504 | 0.004408 ± 0.00032 s | 6.763e-06 ± 1e-05 s | 0.0008021 ± 3.6e-05 s | 0.00x | 0.18x |
| 10 | U1+T(k=0) | 6352 | 0.00341 ± 0.00014 s | 0.0001899 ± 5.2e-05 s | 0.005175 ± 1.9e-05 s | 0.06x | 1.52x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.005285 ± 0.00046 s | 0.0004145 ± 7.2e-05 s | 0.008827 ± 4.5e-05 s | 0.08x | 1.67x |
| 12 | U1 | 853776 | 0.05508 ± 0.014 s | 6.751e-06 ± 1.2e-05 s | 0.01202 ± 0.00024 s | 0.00x | 0.22x |
| 12 | U1+T(k=0) | 71188 | 0.04043 ± 0.0043 s | 0.001457 ± 6e-05 s | 0.07237 ± 0.00014 s | 0.04x | 1.79x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.06697 ± 0.0041 s | 0.003207 ± 8.2e-05 s | 0.1243 ± 0.00021 s | 0.05x | 1.86x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.186e-06 ± 3.8e-09 s | N/A (no decoupled API) | 1.882e-06 ± 1.1e-08 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 9.923e-06 ± 9.8e-06 s | 4.063e-06 ± 8.3e-06 s | 2.833e-05 ± 9.9e-06 s | 0.41x | 2.86x |
| 6 | U1+T(k=0) | 26 | 1.605e-05 ± 1.7e-05 s | 4.276e-05 ± 2.8e-05 s | 3.761e-05 ± 5.6e-06 s | 2.66x | 2.34x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 3.945e-05 ± 4.3e-05 s | 6.994e-05 ± 3.4e-05 s | 4.858e-05 ± 1.7e-05 s | 1.77x | 1.23x |
| 8 | U1 | 1107 | 0.0003594 ± 0.00048 s | 5.649e-06 ± 8.3e-06 s | 5.436e-05 ± 5.4e-06 s | 0.02x | 0.15x |
| 8 | U1+T(k=0) | 142 | 0.0001853 ± 3.9e-05 s | 0.0001564 ± 2.8e-05 s | 0.0001562 ± 1.1e-05 s | 0.84x | 0.84x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0002688 ± 0.00018 s | 0.0002226 ± 3.8e-05 s | 0.0001837 ± 6.1e-06 s | 0.83x | 0.68x |
| 10 | U1 | 8953 | 0.0006695 ± 0.00015 s | 1.302e-05 ± 1.1e-05 s | 0.0002294 ± 6.5e-06 s | 0.02x | 0.34x |
| 10 | U1+T(k=0) | 902 | 0.0006194 ± 6.3e-05 s | 0.001433 ± 0.001 s | 0.001317 ± 6.4e-05 s | 2.31x | 2.13x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.001113 ± 0.00037 s | 0.001388 ± 4.7e-05 s | 0.001643 ± 7.6e-06 s | 1.25x | 1.48x |
| 12 | U1 | 73789 | 0.004728 ± 0.00073 s | 2.616e-05 ± 9.6e-06 s | 0.001756 ± 1.4e-05 s | 0.01x | 0.37x |
| 12 | U1+T(k=0) | 6166 | 0.004518 ± 0.00042 s | 0.01053 ± 3.6e-05 s | 0.01275 ± 0.00042 s | 2.33x | 2.82x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.008848 ± 0.0013 s | 0.0123 ± 0.0011 s | 0.01601 ± 2.2e-05 s | 1.39x | 1.81x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.516e-06 ± 1e-08 s | N/A (no decoupled API) | 3.091e-07 ± 2.7e-08 s |

