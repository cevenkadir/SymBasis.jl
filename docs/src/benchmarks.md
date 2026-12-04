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
| 8 | U1 | 70 | 6.981e-06 ± 1e-05 s | 4.112e-06 ± 7.3e-06 s | 2.276e-05 ± 1.1e-05 s | 0.59x | 3.26x |
| 8 | U1+T(k=0) | 10 | 1.137e-05 ± 1.4e-05 s | 4.144e-05 ± 2.5e-05 s | 2.674e-05 ± 9.5e-06 s | 3.64x | 2.35x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 0.0001245 ± 3.4e-05 s | 9.313e-05 ± 3.5e-05 s | 3.167e-05 ± 8.8e-06 s | 0.75x | 0.25x |
| 10 | U1 | 252 | 1.202e-05 ± 1.2e-05 s | 4.034e-06 ± 7.4e-06 s | 2.063e-05 ± 7.2e-06 s | 0.34x | 1.72x |
| 10 | U1+T(k=0) | 26 | 0.0001472 ± 2.9e-05 s | 5.553e-05 ± 2.4e-05 s | 3.339e-05 ± 7.4e-06 s | 0.38x | 0.23x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.000433 ± 0.0002 s | 0.0001416 ± 3.3e-05 s | 4.011e-05 ± 5.9e-06 s | 0.33x | 0.09x |
| 12 | U1 | 924 | 1.596e-05 ± 1.2e-05 s | 4.147e-06 ± 7.4e-06 s | 2.68e-05 ± 6.7e-06 s | 0.26x | 1.68x |
| 12 | U1+T(k=0) | 80 | 5.753e-05 ± 3.2e-05 s | 0.0001243 ± 2.6e-05 s | 6.26e-05 ± 7e-06 s | 2.16x | 1.09x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 0.000301 ± 0.00024 s | 0.0002631 ± 4.1e-05 s | 8.982e-05 ± 9.3e-06 s | 0.87x | 0.30x |
| 14 | U1 | 3432 | 0.000336 ± 0.00024 s | 4.774e-06 ± 7.6e-06 s | 4.318e-05 ± 4.7e-06 s | 0.01x | 0.13x |
| 14 | U1+T(k=0) | 246 | 0.0002101 ± 0.00023 s | 0.0003743 ± 2.9e-05 s | 0.0001659 ± 8.3e-06 s | 1.78x | 0.79x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.0003675 ± 0.00026 s | 0.0005959 ± 5e-05 s | 0.0002632 ± 9.9e-06 s | 1.62x | 0.72x |
| 16 | U1 | 12870 | 0.0005012 ± 0.00019 s | 6.192e-06 ± 8.8e-06 s | 0.0001082 ± 7e-06 s | 0.01x | 0.22x |
| 16 | U1+T(k=0) | 810 | 0.0004566 ± 0.0003 s | 0.001356 ± 3e-05 s | 0.0005697 ± 1e-05 s | 2.97x | 1.25x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.0008506 ± 0.00049 s | 0.001827 ± 4e-05 s | 0.0009434 ± 1e-05 s | 2.15x | 1.11x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.089e-07 ± 9.6e-10 s | N/A (no decoupled API) | 1.982e-07 ± 1.2e-07 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 8.709e-06 ± 1e-05 s | 4.501e-06 ± 7.2e-06 s | 3.16e-05 ± 1.5e-05 s | 0.52x | 3.63x |
| 8 | U1+T(k=0) | 9 | 1.224e-05 ± 1.5e-05 s | 4.095e-05 ± 2.2e-05 s | 3.411e-05 ± 6.5e-06 s | 3.35x | 2.79x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 4.086e-05 ± 5e-05 s | 9.186e-05 ± 3.4e-05 s | 3.921e-05 ± 8.2e-06 s | 2.25x | 0.96x |
| 10 | U1 | 252 | 9.724e-06 ± 1.1e-05 s | 4.719e-06 ± 7.7e-06 s | 2.985e-05 ± 6.5e-06 s | 0.49x | 3.07x |
| 10 | U1+T(k=0) | 26 | 8.421e-05 ± 5.7e-05 s | 5.922e-05 ± 2.7e-05 s | 4.315e-05 ± 6e-06 s | 0.70x | 0.51x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 9.329e-05 ± 5.6e-05 s | 0.0001469 ± 3.8e-05 s | 5.404e-05 ± 8.1e-06 s | 1.57x | 0.58x |
| 12 | U1 | 924 | 1.961e-05 ± 1.1e-05 s | 3.803e-06 ± 6.3e-06 s | 3.684e-05 ± 6.5e-06 s | 0.19x | 1.88x |
| 12 | U1+T(k=0) | 76 | 0.0001258 ± 5.2e-05 s | 0.0001389 ± 2.8e-05 s | 7.671e-05 ± 7e-06 s | 1.10x | 0.61x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 7.234e-05 ± 3.3e-05 s | 0.000279 ± 4.3e-05 s | 0.0001097 ± 6.8e-06 s | 3.86x | 1.52x |
| 14 | U1 | 3432 | 9.998e-05 ± 3.1e-05 s | 5.037e-06 ± 7.1e-06 s | 4.788e-05 ± 1.1e-05 s | 0.05x | 0.48x |
| 14 | U1+T(k=0) | 246 | 0.0001172 ± 2.8e-05 s | 0.0004556 ± 3.8e-05 s | 0.0001691 ± 1e-05 s | 3.89x | 1.44x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0001539 ± 3.4e-05 s | 0.0006606 ± 4.2e-05 s | 0.0002615 ± 1.1e-05 s | 4.29x | 1.70x |
| 16 | U1 | 12870 | 0.0003166 ± 5.4e-05 s | 6.387e-06 ± 9.2e-06 s | 0.0001079 ± 7.4e-06 s | 0.02x | 0.34x |
| 16 | U1+T(k=0) | 809 | 0.0004339 ± 0.00032 s | 0.001786 ± 2.8e-05 s | 0.0005772 ± 1.7e-05 s | 4.12x | 1.33x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0007312 ± 0.00034 s | 0.002187 ± 4.3e-05 s | 0.0009375 ± 1.5e-05 s | 2.99x | 1.28x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.594e-07 ± 9.1e-10 s | N/A (no decoupled API) | 1.496e-06 ± 3.3e-09 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 9.346e-06 ± 1e-05 s | 5.158e-06 ± 9.1e-06 s | 3.592e-05 ± 1.6e-05 s | 0.55x | 3.84x |
| 4 | U1+T(k=0) | 10 | 1.115e-05 ± 1.3e-05 s | 0.0003944 ± 0.0012 s | 4.127e-05 ± 8.7e-06 s | 35.36x | 3.70x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.235e-05 ± 1.4e-05 s | 5.18e-05 ± 4e-05 s | 4.398e-05 ± 8e-06 s | 4.19x | 3.56x |
| 6 | U1 | 400 | 2.016e-05 ± 1.9e-05 s | 5.02e-06 ± 8.9e-06 s | 3.989e-05 ± 8.2e-06 s | 0.25x | 1.98x |
| 6 | U1+T(k=0) | 68 | 5.226e-05 ± 2.8e-05 s | 3.946e-05 ± 2.9e-05 s | 7.35e-05 ± 8.1e-06 s | 0.76x | 1.41x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 8.924e-05 ± 6.4e-05 s | 8.069e-05 ± 4.2e-05 s | 0.0001123 ± 9.3e-06 s | 0.90x | 1.26x |
| 8 | U1 | 4900 | 0.0003136 ± 2.3e-05 s | 5.226e-06 ± 8.5e-06 s | 0.0001206 ± 7.2e-06 s | 0.02x | 0.38x |
| 8 | U1+T(k=0) | 618 | 0.0005732 ± 0.00023 s | 8.886e-05 ± 2.8e-05 s | 0.0004156 ± 1.5e-05 s | 0.16x | 0.73x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.0009716 ± 0.001 s | 0.0001847 ± 4.3e-05 s | 0.0007121 ± 1e-05 s | 0.19x | 0.73x |
| 10 | U1 | 63504 | 0.002834 ± 0.00082 s | 5.739e-06 ± 9.6e-06 s | 0.0008699 ± 1.2e-05 s | 0.00x | 0.31x |
| 10 | U1+T(k=0) | 6352 | 0.003738 ± 0.00038 s | 0.0002624 ± 6.7e-05 s | 0.005268 ± 3.5e-05 s | 0.07x | 1.41x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.005663 ± 0.0009 s | 0.0005678 ± 4.1e-05 s | 0.009104 ± 3.5e-05 s | 0.10x | 1.61x |
| 12 | U1 | 853776 | 0.01811 ± 0.0037 s | 5.995e-06 ± 9.1e-06 s | 0.01353 ± 0.00022 s | 0.00x | 0.75x |
| 12 | U1+T(k=0) | 71188 | 0.0407 ± 0.0022 s | 0.001211 ± 5.5e-05 s | 0.07323 ± 0.00029 s | 0.03x | 1.80x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.06887 ± 0.0029 s | 0.002755 ± 6.5e-05 s | 0.1267 ± 0.00042 s | 0.04x | 1.84x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.087e-06 ± 4.5e-09 s | N/A (no decoupled API) | 1.846e-06 ± 8.8e-08 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 1.211e-05 ± 1e-05 s | 4.105e-06 ± 6.9e-06 s | 3.747e-05 ± 1.1e-05 s | 0.34x | 3.09x |
| 6 | U1+T(k=0) | 26 | 1.899e-05 ± 1.6e-05 s | 4.385e-05 ± 2.5e-05 s | 4.958e-05 ± 9e-06 s | 2.31x | 2.61x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 4.332e-05 ± 2.6e-05 s | 0.001595 ± 0.0048 s | 5.346e-05 ± 7.6e-06 s | 36.81x | 1.23x |
| 8 | U1 | 1107 | 0.0003995 ± 0.0008 s | 5.639e-06 ± 7.3e-06 s | 6.38e-05 ± 5.6e-06 s | 0.01x | 0.16x |
| 8 | U1+T(k=0) | 142 | 0.0001208 ± 6.7e-05 s | 0.0004126 ± 0.00082 s | 0.0001675 ± 7.4e-06 s | 3.41x | 1.39x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0001998 ± 4.3e-05 s | 0.0002383 ± 3.4e-05 s | 0.0001992 ± 1.4e-05 s | 1.19x | 1.00x |
| 10 | U1 | 8953 | 0.0005195 ± 0.00033 s | 9.478e-06 ± 8.4e-06 s | 0.0002412 ± 1.4e-05 s | 0.02x | 0.46x |
| 10 | U1+T(k=0) | 902 | 0.0007453 ± 0.00026 s | 0.001224 ± 3e-05 s | 0.001244 ± 1.7e-05 s | 1.64x | 1.67x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.001051 ± 0.00022 s | 0.001568 ± 3.7e-05 s | 0.001481 ± 1.8e-05 s | 1.49x | 1.41x |
| 12 | U1 | 73789 | 0.002522 ± 0.00061 s | 2.348e-05 ± 1.1e-05 s | 0.001802 ± 2.8e-05 s | 0.01x | 0.71x |
| 12 | U1+T(k=0) | 6166 | 0.005028 ± 0.00089 s | 0.01175 ± 6.2e-05 s | 0.01182 ± 4.8e-05 s | 2.34x | 2.35x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.00805 ± 0.00079 s | 0.01397 ± 6.1e-05 s | 0.0141 ± 8.8e-05 s | 1.74x | 1.75x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.41e-06 ± 4.9e-09 s | N/A (no decoupled API) | 4.725e-07 ± 2.9e-07 s |

