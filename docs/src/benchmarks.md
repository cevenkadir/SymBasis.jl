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
| 8 | U1 | 70 | 6.854e-06 ± 1.2e-05 s | 3.417e-06 ± 7.6e-06 s | 2.124e-05 ± 1.8e-05 s | 0.50x | 3.10x |
| 8 | U1+T(k=0) | 10 | 1.069e-05 ± 1.6e-05 s | 4.292e-05 ± 3e-05 s | 2.074e-05 ± 5.3e-06 s | 4.01x | 1.94x |
| 8 | U1+T(k=0)+P(p=1) | 8 | 0.000156 ± 0.00027 s | 7.975e-05 ± 3.6e-05 s | 2.735e-05 ± 7.5e-06 s | 0.51x | 0.18x |
| 10 | U1 | 252 | 1.282e-05 ± 1.5e-05 s | 4.018e-06 ± 7.8e-06 s | 1.584e-05 ± 3e-06 s | 0.31x | 1.24x |
| 10 | U1+T(k=0) | 26 | 0.0001951 ± 0.00029 s | 6.292e-05 ± 3e-05 s | 2.733e-05 ± 3.8e-06 s | 0.32x | 0.14x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 0.0004659 ± 0.00031 s | 0.0001331 ± 4.7e-05 s | 3.424e-05 ± 3.7e-06 s | 0.29x | 0.07x |
| 12 | U1 | 924 | 2.8e-05 ± 1.5e-05 s | 4.246e-06 ± 8.4e-06 s | 2.061e-05 ± 2.7e-06 s | 0.15x | 0.74x |
| 12 | U1+T(k=0) | 80 | 5.208e-05 ± 3e-05 s | 0.0001116 ± 2.8e-05 s | 5.568e-05 ± 3.8e-06 s | 2.14x | 1.07x |
| 12 | U1+T(k=0)+P(p=1) | 50 | 5.915e-05 ± 3.5e-05 s | 0.0002295 ± 4.5e-05 s | 8.118e-05 ± 7.8e-06 s | 3.88x | 1.37x |
| 14 | U1 | 3432 | 0.0005137 ± 0.00094 s | 5e-06 ± 8.6e-06 s | 3.61e-05 ± 5.2e-06 s | 0.01x | 0.07x |
| 14 | U1+T(k=0) | 246 | 0.0001975 ± 3.4e-05 s | 0.0003015 ± 3.1e-05 s | 0.0001643 ± 8.5e-06 s | 1.53x | 0.83x |
| 14 | U1+T(k=0)+P(p=1) | 133 | 0.000208 ± 3.9e-05 s | 0.0004812 ± 4.7e-05 s | 0.0002488 ± 5.9e-06 s | 2.31x | 1.20x |
| 16 | U1 | 12870 | 0.0009852 ± 0.00096 s | 6.209e-06 ± 9.8e-06 s | 8.524e-05 ± 4.3e-06 s | 0.01x | 0.09x |
| 16 | U1+T(k=0) | 810 | 0.0003211 ± 4.1e-05 s | 0.001093 ± 3.4e-05 s | 0.0005567 ± 1e-05 s | 3.40x | 1.73x |
| 16 | U1+T(k=0)+P(p=1) | 440 | 0.0005645 ± 0.00024 s | 0.001411 ± 5.9e-05 s | 0.0008894 ± 1.5e-05 s | 2.50x | 1.58x |

### Spin-1/2 — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 9.139e-08 ± 4.4e-09 s | N/A (no decoupled API) | 1.669e-07 ± 1.7e-09 s |

### Spinless fermion — basis construction

```@example benchmarks
plot_construction("fermion", "Spinless fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 8 | U1 | 70 | 6.991e-06 ± 1.2e-05 s | 3.443e-06 ± 7.5e-06 s | 2.272e-05 ± 9.3e-06 s | 0.49x | 3.25x |
| 8 | U1+T(k=0) | 9 | 9.662e-06 ± 1.5e-05 s | 3.867e-05 ± 2.6e-05 s | 2.525e-05 ± 4.6e-06 s | 4.00x | 2.61x |
| 8 | U1+T(k=0)+P(p=1) | 6 | 3.121e-05 ± 4.4e-05 s | 7.954e-05 ± 3.4e-05 s | 3.02e-05 ± 6.3e-06 s | 2.55x | 0.97x |
| 10 | U1 | 252 | 1.192e-05 ± 1.3e-05 s | 3.948e-06 ± 7.9e-06 s | 2.021e-05 ± 3e-06 s | 0.33x | 1.70x |
| 10 | U1+T(k=0) | 26 | 3.326e-05 ± 3.1e-05 s | 5.991e-05 ± 3e-05 s | 3.411e-05 ± 8.6e-06 s | 1.80x | 1.03x |
| 10 | U1+T(k=0)+P(p=1) | 16 | 4.276e-05 ± 3.6e-05 s | 0.000129 ± 4.6e-05 s | 3.771e-05 ± 3.2e-06 s | 3.02x | 0.88x |
| 12 | U1 | 924 | 2.721e-05 ± 1.5e-05 s | 4.218e-06 ± 8.3e-06 s | 2.674e-05 ± 5.1e-06 s | 0.16x | 0.98x |
| 12 | U1+T(k=0) | 76 | 5.373e-05 ± 3.2e-05 s | 0.0001312 ± 3.2e-05 s | 6.15e-05 ± 4.2e-06 s | 2.44x | 1.14x |
| 12 | U1+T(k=0)+P(p=1) | 33 | 6.28e-05 ± 4e-05 s | 0.000242 ± 4.5e-05 s | 7.884e-05 ± 4.4e-06 s | 3.85x | 1.26x |
| 14 | U1 | 3432 | 0.0001704 ± 4e-05 s | 5.024e-06 ± 8.1e-06 s | 3.443e-05 ± 3.7e-06 s | 0.03x | 0.20x |
| 14 | U1+T(k=0) | 246 | 0.0001207 ± 5.4e-05 s | 0.0003935 ± 3.3e-05 s | 0.0001584 ± 5.7e-06 s | 3.26x | 1.31x |
| 14 | U1+T(k=0)+P(p=1) | 113 | 0.0003646 ± 0.00038 s | 0.0005549 ± 5e-05 s | 0.0002474 ± 6.5e-06 s | 1.52x | 0.68x |
| 16 | U1 | 12870 | 0.0008083 ± 0.00025 s | 6.494e-06 ± 1e-05 s | 8.664e-05 ± 5.3e-06 s | 0.01x | 0.11x |
| 16 | U1+T(k=0) | 809 | 0.0004683 ± 0.00028 s | 0.001487 ± 3.6e-05 s | 0.0005482 ± 7.3e-06 s | 3.18x | 1.17x |
| 16 | U1+T(k=0)+P(p=1) | 422 | 0.0006839 ± 0.00049 s | 0.001765 ± 5.3e-05 s | 0.0008878 ± 1.5e-05 s | 2.58x | 1.30x |

### Spinless fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 16 | U1+T(k=0)+P(p=1) | 10000 | 1.416e-07 ± 2.6e-09 s | N/A (no decoupled API) | 1.554e-06 ± 1.9e-08 s |

### Spinful fermion — basis construction

```@example benchmarks
plot_construction("spinful_fermion", "Spinful fermion")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 4 | U1 | 36 | 7.366e-06 ± 1.3e-05 s | 5.686e-06 ± 1.1e-05 s | 2.768e-05 ± 1.6e-05 s | 0.77x | 3.76x |
| 4 | U1+T(k=0) | 10 | 1.021e-05 ± 1.7e-05 s | 2.82e-05 ± 3.4e-05 s | 2.873e-05 ± 6.6e-06 s | 2.76x | 2.81x |
| 4 | U1+T(k=0)+P(p=1) | 6 | 1.116e-05 ± 1.6e-05 s | 4.612e-05 ± 4.1e-05 s | 3.198e-05 ± 6.3e-06 s | 4.13x | 2.87x |
| 6 | U1 | 400 | 2.323e-05 ± 1.6e-05 s | 7.79e-06 ± 1.8e-05 s | 2.714e-05 ± 3.4e-06 s | 0.34x | 1.17x |
| 6 | U1+T(k=0) | 68 | 0.0003772 ± 0.00097 s | 3.965e-05 ± 3.9e-05 s | 5.527e-05 ± 4.6e-06 s | 0.11x | 0.15x |
| 6 | U1+T(k=0)+P(p=1) | 38 | 5.897e-05 ± 3.3e-05 s | 0.0001291 ± 0.00023 s | 8.434e-05 ± 9e-06 s | 2.19x | 1.43x |
| 8 | U1 | 4900 | 0.0003708 ± 0.00028 s | 6.193e-06 ± 1.2e-05 s | 8.293e-05 ± 8.6e-06 s | 0.02x | 0.22x |
| 8 | U1+T(k=0) | 618 | 0.0002901 ± 5.2e-05 s | 7.612e-05 ± 4.2e-05 s | 0.0004068 ± 8.2e-06 s | 0.26x | 1.40x |
| 8 | U1+T(k=0)+P(p=1) | 318 | 0.0008528 ± 0.00091 s | 0.000153 ± 5.6e-05 s | 0.0006965 ± 1.2e-05 s | 0.18x | 0.82x |
| 10 | U1 | 63504 | 0.004515 ± 0.00046 s | 6.281e-06 ± 1.2e-05 s | 0.0007938 ± 3.2e-05 s | 0.00x | 0.18x |
| 10 | U1+T(k=0) | 6352 | 0.00401 ± 0.00096 s | 0.0001916 ± 4.5e-05 s | 0.005246 ± 2.3e-05 s | 0.05x | 1.31x |
| 10 | U1+T(k=0)+P(p=1) | 3212 | 0.00527 ± 0.00058 s | 0.001593 ± 0.0038 s | 0.008919 ± 3.2e-05 s | 0.30x | 1.69x |
| 12 | U1 | 853776 | 0.05514 ± 0.011 s | 6.328e-06 ± 1.1e-05 s | 0.0122 ± 0.0002 s | 0.00x | 0.22x |
| 12 | U1+T(k=0) | 71188 | 0.0402 ± 0.0027 s | 0.001471 ± 5.7e-05 s | 0.07303 ± 0.00031 s | 0.04x | 1.82x |
| 12 | U1+T(k=0)+P(p=1) | 35694 | 0.06875 ± 0.0037 s | 0.00319 ± 7.5e-05 s | 0.1254 ± 0.00022 s | 0.05x | 1.82x |

### Spinful fermion — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.192e-06 ± 1.1e-08 s | N/A (no decoupled API) | 1.89e-06 ± 1.5e-08 s |

### Boson (d=3) — basis construction

```@example benchmarks
plot_construction("boson", "Boson (d=3)")
```

| N | config | dim | SymBasis | XDiag | QuSpin | XDiag/SymBasis | QuSpin/SymBasis |
|---|---|---|---|---|---|---|---|
| 6 | U1 | 141 | 1.346e-05 ± 1.8e-05 s | 4.776e-06 ± 8.9e-06 s | 2.664e-05 ± 7.8e-06 s | 0.35x | 1.98x |
| 6 | U1+T(k=0) | 26 | 1.716e-05 ± 2e-05 s | 4.461e-05 ± 2.7e-05 s | 3.911e-05 ± 1.2e-05 s | 2.60x | 2.28x |
| 6 | U1+T(k=0)+P(p=1) | 18 | 6.906e-05 ± 5.4e-05 s | 7.366e-05 ± 3.3e-05 s | 4.654e-05 ± 6.7e-06 s | 1.07x | 0.67x |
| 8 | U1 | 1107 | 0.0003188 ± 0.00034 s | 6.476e-06 ± 9.5e-06 s | 5.241e-05 ± 3.5e-06 s | 0.02x | 0.16x |
| 8 | U1+T(k=0) | 142 | 0.0002318 ± 0.00022 s | 0.0001612 ± 3.3e-05 s | 0.0001474 ± 1.1e-05 s | 0.70x | 0.64x |
| 8 | U1+T(k=0)+P(p=1) | 84 | 0.0002741 ± 0.00021 s | 0.0002276 ± 4.3e-05 s | 0.0001893 ± 8.6e-06 s | 0.83x | 0.69x |
| 10 | U1 | 8953 | 0.0005905 ± 0.00022 s | 1.137e-05 ± 1.2e-05 s | 0.0002297 ± 5e-06 s | 0.02x | 0.39x |
| 10 | U1+T(k=0) | 902 | 0.0006051 ± 4.9e-05 s | 0.001212 ± 0.0002 s | 0.001281 ± 3.9e-05 s | 2.00x | 2.12x |
| 10 | U1+T(k=0)+P(p=1) | 486 | 0.001163 ± 0.00042 s | 0.001338 ± 4e-05 s | 0.001631 ± 2.6e-05 s | 1.15x | 1.40x |
| 12 | U1 | 73789 | 0.005206 ± 0.0018 s | 2.786e-05 ± 1.1e-05 s | 0.001778 ± 2.9e-05 s | 0.01x | 0.34x |
| 12 | U1+T(k=0) | 6166 | 0.004992 ± 0.00094 s | 0.01001 ± 2.7e-05 s | 0.01234 ± 6e-05 s | 2.00x | 2.47x |
| 12 | U1+T(k=0)+P(p=1) | 3179 | 0.008415 ± 0.00079 s | 0.0116 ± 7e-05 s | 0.01607 ± 6.8e-05 s | 1.38x | 1.91x |

### Boson (d=3) — representative lookup (seconds/call, amortized over batch)

| N | config | nsamples | SymBasis | XDiag | QuSpin |
|---|---|---|---|---|---|
| 12 | U1+T(k=0)+P(p=1) | 10000 | 1.526e-06 ± 6e-09 s | N/A (no decoupled API) | 3.059e-07 ± 1.2e-08 s |

