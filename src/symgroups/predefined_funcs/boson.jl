using SymBasis.Miscs: combos_boson_sum

"""
    TotalBosonicNumber <: SymBasis.SymGroups.AbstractSymSpec

A concrete subtype of [`SymBasis.SymGroups.AbstractSymSpec`](@ref) representing a bosonic
particle number conservation specification.

# Constructor Arguments
- `n_particles::Integer`: The target total particle number quantum number.
- `N::Integer`: The number of sites.

# Returns
- [`SymBasis.SymGroups.TotalBosonicNumber`](@ref): An instance of
    `TotalBosonicNumber` with the number of particles converted to an
    integer.
"""
struct TotalBosonicNumber <: AbstractSymSpec
    n_particles::Int
    N::Int

    function TotalBosonicNumber(n_particles::Integer, N::Integer)
        n_particles >= 0 || throw(
            ArgumentError("Number of particles must be non-negative, got $n_particles")
        )

        return new(n_particles, N)
    end
end

"""
    sym(ss::TotalBosonicNumber, dofo::DoFObject{B}) where {B}

Create a symmetry group for particle conservation for the given bosonic DoF-object `dofo`,
and target total particle number specification `ss`.

A given total particle number is usually reachable through several digit-count signatures
(e.g. `N_b = 3` on 5 sites with `n_max = 2` admits both `(N0, N1, N2) = (2, 3, 0)` and
`(3, 1, 1)`). Those are folded into a single cycle carrying a
[`SymBasis.SymGroups.WeightedCounts`](@ref), so `length(sg.cycles)` does not track the number
of signatures; with a single signature the plain `N0`, …, `N(B-1)` cycle is kept.

# Arguments
- `ss::TotalBosonicNumber`: The particle number conservation specification, containing the
    target total particle number quantum number and the number of sites.
- `dofo::DoFObject{B}`: The bosonic DoF-object for which to create the symmetry group.

# Returns
- [`SymBasis.SymGroups.SymGroup`](@ref): The symmetry group for particle conservation.
"""
function sym(ss::TotalBosonicNumber, dofo::DoFObject{B}) where {B}
    dofo.type == :Boson ||
        throw(ArgumentError("expected a Boson DoF-object, got $(dofo.type)"))

    all_boson_sumₛ = combos_boson_sum(dofo.ldof[end], ss.n_particles, ss.N)

    # Digit `d` carries `d` bosons, so the sector is one weighted digit-count constraint and
    # all its signatures collapse into a single cycle.
    cyclesₛ = _counts_cycles(all_boson_sumₛ, (collect(0:(B-1)),), Val(B), ss.N)

    N_sym = SymGroup(
        dofo,
        cyclesₛ,
        check_Ns,
        apply_Ns,
        phase_unity,
        ones(Bool, length(cyclesₛ)),
        ss.N,
    )

    return N_sym
end

@deprecate ParticleNumberConservation TotalBosonicNumber
