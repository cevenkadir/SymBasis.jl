
using SymBasis.DigitBase: BaseInt, BaseIntRange, base_number_to_string, _max_value
using SymBasis.SymGroups:
    AbstractSymmetryGroup, SymGroup, CombSymGroup, _apply_all, _apply_phase_all,
    _candidate_states, _is_identity, apply_Ns
using SymBasis.DoFObjects: DoFObject, bint
using OrderedCollections: OrderedDict
import SymBasis.DigitBase: base, valuetype
import SymBasis.SymGroups: factortype

"""
    Basis{T,T_n<:Number,T_sg}
    Basis(
        states::AbstractVector{T},
        norms::AbstractVector{T_n},
        sg::Union{AbstractSymmetryGroup,Nothing}=nothing
    ) where {T,T_n<:Number}

A basis struct consisting of a collection of basis states and their corresponding norms. The
basis states are represented using [`SymBasis.DigitBase.BaseInt`](@ref), which allows for
efficient representation and manipulation of states in different bases.

# Fields
- `index_map::OrderedDict{T,Int}`: The basis states, in basis order, each mapped to its
    position, where `T` is the type of the basis states. [`state_index`](@ref) looks
    states up here.
- `norms::Vector{T_n}`: A vector of norms corresponding to each basis state, where
    `T_n` is the data type for the norms.
- `sg::T_sg`: An optional symmetry group associated with the basis
    (`T_sg <: Union{AbstractSymmetryGroup,Nothing}`). It can be either a
    [`SymBasis.SymGroups.SymGroup`](@ref) or a [`SymBasis.SymGroups.CombSymGroup`](@ref), or
    `nothing` if no symmetry group is associated.

The states themselves are read with [`basis_states`](@ref). The former `states` field is
still readable as `b.states`, but this is deprecated.

# Type parameters
- `T`: The element type of `states`.
- `T_n<:Number`: The element type of `norms`, see [`normtype`](@ref). Promoted with the
    factor type of the symmetry group it gives the factor type of the basis, see
    [`SymBasis.SymGroups.factortype`](@ref).
- `T_sg`: The concrete type of the `sg` field. It exists only to keep the field type
    concrete, so that field access is inferable and code using a `Basis` is specialized. It
    is inferred by the constructor and is not meant to be chosen by users.

# Constructor Arguments
The constructor takes `states::AbstractVector{T}`, `norms::AbstractVector{T_n}` and
optionally `sg::Union{AbstractSymmetryGroup,Nothing}`. `norms` and `sg` are stored in the
field of the same name, `norms` converted to a `Vector`; `states` is copied into
`index_map`.

# Returns
- [`SymBasis.Bases.Basis`](@ref)`{T,T_n}`: A new [`SymBasis.Bases.Basis`](@ref) instance
    containing the provided states, norms and optional symmetry group.

The constructor checks that the length of states matches the length of norms and that no
state occurs twice, and throws an `ArgumentError` otherwise.

# Destructuring
A `Basis` can be unpacked as `states, norms = b` or `states, norms, sg = b`. `Basis` is not a collection: it is not iterable and has no `length`, so
`for x in b`, `collect(b)` and `length(b)` throw a `MethodError`. Use
`length(basis_states(b))` for the number of states.
"""
struct Basis{T,T_n<:Number,T_sg<:Union{AbstractSymmetryGroup,Nothing}}
    index_map::OrderedDict{T,Int}
    norms::Vector{T_n}
    sg::T_sg
    function Basis(
        states::AbstractVector{T},
        norms::AbstractVector{T_n},
        sg::Union{AbstractSymmetryGroup,Nothing}=nothing,
    ) where {T,T_n<:Number}
        length(states) == length(norms) ||
            throw(
                ArgumentError(
                    "Length of states and norms must be equal, got $(length(states)) and $(length(norms))"
                ),
            )
        index_map = OrderedDict{T,Int}()
        sizehint!(index_map, length(states))
        for (i, state) in enumerate(states)
            index_map[state] = i
        end
        length(index_map) == length(states) ||
            throw(ArgumentError("states must not contain a state more than once"))
        return new{T,T_n,typeof(sg)}(index_map, norms, sg)
    end
end

"""
    basis_states(b::SymBasis.Bases.Basis{T}) where {T}

Return the basis states of `b` in basis order, so that `basis_states(b)[n]` is the state at
position `n` and `b.norms[n]` its norm.

The returned vector is the storage of the basis, not a copy, and must not be mutated.

# Arguments
- `b::`[`SymBasis.Bases.Basis`](@ref)`{T}`: The basis to read the states from.

# Returns
- `Vector{T}`: The basis states in basis order.
"""
@inline basis_states(b::Basis) = getfield(b, :index_map).keys

# this ensures backwards compatibility with direct indexing of `Basis.states`
@inline function Base.getproperty(b::Basis, name::Symbol)
    if name === :states
        Base.depwarn(
            "`b.states` is deprecated, use `basis_states(b)` instead.", :getproperty
        )
        return basis_states(b)
    end
    return getfield(b, name)
end

base(b::Basis) = base(eltype(basis_states(b)))
valuetype(b::Basis) = valuetype(eltype(basis_states(b)))

"""
    normtype(b::Basis)

Return the element type of the norms of the basis `b`.
"""
normtype(::Basis{<:Any,T_n}) where {T_n} = T_n

factortype(b::Basis) = _basis_factortype(normtype(b), b.sg)

# Factor type of a basis with norms of type `T_n` and symmetry group `sg`.
_basis_factortype(::Type{T_n}, ::Nothing) where {T_n} = T_n
function _basis_factortype(::Type{T_n}, sg::AbstractSymmetryGroup) where {T_n}
    F = factortype(sg)
    return promote_type(T_n, isconcretetype(F) ? F : ComplexF64)
end

function Base.isequal(b1::Basis{T,T_n}, b2::Basis{T,T_n}) where {T,T_n}
    return isequal(basis_states(b1), basis_states(b2)) && isequal(b1.norms, b2.norms) &&
           isequal(b1.sg, b2.sg)
end

function Base.:(==)(b1::Basis{T,T_n}, b2::Basis{T,T_n}) where {T,T_n}
    return basis_states(b1) == basis_states(b2) && b1.norms == b2.norms && b1.sg == b2.sg
end

# Type-identifying salt for `hash(::Basis)`.
const _BASIS_HASH_SEED = 0x6f1d3a5c9b27e841 % UInt

function Base.hash(b::Basis, h::UInt)
    return hash(basis_states(b), hash(b.norms, hash(b.sg, h + _BASIS_HASH_SEED)))
end

# Destructuring (`states, norms = b`, `states, norms, sg = b`) lowers to
# `Base.indexed_iterate`, not `iterate`. Defining it directly keeps destructuring type-stable
# and allocation-free without making `Basis` a (misleading) 3-element collection:
# `for x in b`, `collect(b)` and `length(b)` are deliberately undefined; use
# `basis_states(b)`, `b.norms`, `b.sg`.
@inline function Base.indexed_iterate(b::Basis, i::Int, _=1)
    if i == 1
        return (basis_states(b), 2)
    elseif i == 2
        return (b.norms, 3)
    elseif i == 3
        return (b.sg, 4)
    end

    throw(BoundsError(b, i))
end

"""
    state_index(b::SymBasis.Bases.Basis{T}, state::T) where {T}

Return the index of `state` in [`basis_states`](@ref)`(b)`, or `nothing` if it is not a basis
state.

The lookup is a hash lookup in `b.index_map` (`O(1)`), whatever the order of the states. This
is the efficient way to map a representative state back to its basis index when assembling
operators.

# Arguments
- `b::`[`SymBasis.Bases.Basis`](@ref)`{T}`: The basis to look the state up in.
- `state::T`: The state to look up.

# Returns
- `Union{Int,Nothing}`: The index of `state` in `basis_states(b)`, or `nothing` if absent.
"""
state_index(b::Basis{T}, state::T) where {T} = get(b.index_map, state, nothing)

"""
    Base.in(state::T, b::SymBasis.Bases.Basis{T}) where {T}

Check whether `state` is one of the basis states of `b`, using the same fast lookup as
[`state_index`](@ref).

# Arguments
- `state::T`: The state to test.
- `b::`[`SymBasis.Bases.Basis`](@ref)`{T}`: The basis to test against.

# Returns
- `Bool`: `true` if `state` is a basis state of `b`, `false` otherwise.
"""
Base.in(state::T, b::Basis{T}) where {T} = state_index(b, state) !== nothing

function Base.summary(io::IO, b::Basis{T}) where {T}
    print(io, "Basis{$T,$(normtype(b))} with ", length(basis_states(b)), " states")
end

# Whether the norms are shown. Norms of type `Bool` are all one.
_shows_norms(b::Basis) = normtype(b) !== Bool

function Base.show(io::IO, b::Basis{T}) where {T}
    compact = get(io, :compact, false)
    print(io, "Basis{$T,$(normtype(b))}(")
    if compact
        print(io, "states=", length(basis_states(b)))
        _shows_norms(b) && print(io, ", norms=", length(b.norms))
    else
        print(io, "\n\tstates = ")
        show(io, basis_states(b))
        if _shows_norms(b)
            print(io, ",\n\tnorms  = ")
            show(io, b.norms)
        end
        print(io, "\n")
    end
    print(io, ")")
    return nothing
end

function Base.show(io::IO, ::MIME"text/plain", b::Basis{T}) where {T}
    n = length(basis_states(b))
    println(io, "Basis{$T,$(normtype(b))} with $n state$(n == 1 ? "" : "s")")

    # shorter indent (2 spaces)
    ind = "  "
    ind2 = "    "

    println(io, ind, "states: ", typeof(basis_states(b)))
    _shows_norms(b) && println(io, ind, "norms : ", typeof(b.norms))
    println(io, ind, "symmetry group: ", typeof(b.sg))

    n == 0 && return nothing

    m = min(n, get(io, :limit, true) ? 10 : n)
    plural = m == 1 ? "" : "s"
    println(io, ind, "first $m state$plural", _shows_norms(b) ? "/norm$plural:" : ":")

    st_strs = [sprint(show, basis_states(b)[i]) for i in 1:m]
    wmax = maximum(textwidth.(st_strs))
    gap = 2

    for i in 1:m
        s = st_strs[i]
        print(io, ind2, s)
        if _shows_norms(b)
            print(io, ' '^max(gap, wmax - textwidth(s) + gap))
            print(io, "(norm=")
            show(io, b.norms[i])
            print(io, ")")
        end
        println(io)
    end

    if m < n
        println(io, ind2, "⋮")
    end

    return nothing
end

"""
    basis(
        dofo::DoFObject,
        N::Integer;
        norm_type::Union{Type,Nothing}=nothing,
        is_sorted::Bool=false
    )

Generates the full basis for a DoF-object without symmetry considerations. All its norms are
one and of type `Bool`.

# Arguments
- `dofo::`[`SymBasis.DoFObjects.DoFObject`](@ref): The DoF-object for which the basis is to
    be generated.
- `N::Integer`: The number of sites.

# Keyword Arguments
- `norm_type::Union{Type,Nothing}=nothing`: Deprecated and has no effect.
- `is_sorted::Bool=false`: Retained for backwards compatibility and has no effect: the
    states are enumerated in ascending order, so the returned basis is always sorted.

# Returns
- [`SymBasis.Bases.Basis`](@ref): The generated basis.
"""
function basis(
    dofo::DoFObject,
    N::Integer;
    norm_type::Union{Type,Nothing}=nothing,
    is_sorted::Bool=false,
)
    _deprecate_norm_type(norm_type)
    TB = bint(dofo)
    states = collect(TB(0):TB(_max_value(valuetype(TB), Val(base(TB)), N)))
    norms = ones(Bool, length(states))
    # The scan is over an ascending range, so the output is sorted by construction and
    # `is_sorted` needs no extra work.
    return Basis(states, norms)
end

"""
    _OrbitDedup{T}

Counts the distinct states visited in one symmetry orbit, reset between orbits and reused
for the whole chunk.

Small groups scan a linear buffer. Groups of 32 or more cycles (2D lattices, say) switch to
an open-addressing table, where each slot carries the `generation` it was last written in
rather than a validity flag — so resetting is an increment instead of a `fill!` over the
whole table.
"""
mutable struct _OrbitDedup{T}
    use_hash::Bool
    seen::Vector{T}       # linear mode: the states of the current orbit
    slots::Vector{T}      # hash mode: open-addressing table, `mask + 1` entries
    stamps::Vector{Int32} # hash mode: generation each slot was last written in
    generation::Int32
    mask::Int
    count::Int
end

function _OrbitDedup(::Type{T}, n_cycles::Int) where {T}
    n_cycles < 32 && return _OrbitDedup{T}(
        false, Vector{T}(undef, n_cycles), T[], Int32[], Int32(0), 0, 0
    )
    n_slots = max(8, nextpow(2, 2 * n_cycles))
    return _OrbitDedup{T}(
        true, T[], Vector{T}(undef, n_slots), zeros(Int32, n_slots), Int32(0), n_slots - 1,
        0,
    )
end

@inline function _dedup_reset!(d::_OrbitDedup)
    d.count = 0
    if d.use_hash
        if d.generation == typemax(Int32)
            fill!(d.stamps, Int32(0))
            d.generation = Int32(0)
        end
        d.generation += Int32(1)
    end
    return d
end

# murmur3 finalizer
@inline function _mix64(v)
    z = v % UInt64
    z ⊻= z >>> 33
    z *= 0xff51afd7ed558ccd
    z ⊻= z >>> 33
    return z
end

# The `@inbounds` accesses rest on one invariant: at most `n_cycles` insertions follow a
# `_dedup_reset!` (one per cycle of the group). Linear mode then has room in `seen`
# (`count < n_cycles` before each insertion), and hash mode keeps its load factor at most
# 1/2, so the probe loop terminates and `i` stays in `1:mask+1`.
@inline function _dedup_insert!(d::_OrbitDedup{T}, v::T) where {T}
    if d.use_hash
        i = (Int(_mix64(v) & 0x7fffffffffffffff) & d.mask) + 1
        @inbounds while d.stamps[i] == d.generation
            d.slots[i] == v && return nothing
            i = (i & d.mask) + 1
        end
        @inbounds d.stamps[i] = d.generation
        @inbounds d.slots[i] = v
    else
        @inbounds for k in 1:d.count
            d.seen[k] == v && return nothing
        end
        @inbounds d.seen[d.count+1] = v
    end
    d.count += 1
    return nothing
end

"""
    _dim_elements(cycles::AbstractArray{<:Tuple,D}) where {D}

Extract, for each dimension of a `CombSymGroup`'s cycle product, the vector of that
dimension's distinct symmetry elements. `cycles` is built from `Base.product`, so the
dim-`i` component of the cycle at CartesianIndex `I` depends only on `I[i]`.
"""
function _dim_elements(cycles::AbstractArray{<:Tuple,D}) where {D}
    corner = first(CartesianIndices(cycles)).I
    return ntuple(Val(D)) do i
        [cycles[Base.setindex(corner, k, i)...][i] for k in axes(cycles, i)]
    end
end

# Evaluate each dimension's check once per distinct element of that dimension (instead of once
# per flattened cycle). Returns `false` as soon as some dimension has no valid element, in
# which case no cycle of the product can be valid for `state₀`. Dimension `S` (0 for none) is
# taken as already satisfied -- see `_candidates_satisfy_check`.
# Generated so the per-dimension loops are fully unrolled with no tuple juggling. A plain
# `Val`-indexed recursion matches it for `D <= 3` but stops inferring at `D = 4` and then
# allocates per state, so the number of dimensions is not bounded by inference limits here.
@generated function _fill_valid!(
    valid::NTuple{D,Any}, checks::NTuple{D,Any}, elems::NTuple{D,Any}, state₀, ::Val{S}
) where {D,S}
    body = Expr(:block)
    for i in 1:D
        if i == S
            push!(body.args, :(fill!(valid[$i], true)))
            continue
        end
        vs, es, chk, ok, anyok = gensym(:vs), gensym(:es), gensym(:chk),
        gensym(:ok), gensym(:anyok)
        push!(body.args, quote
            $vs = valid[$i]
            $es = elems[$i]
            $chk = checks[$i]
            $anyok = false
            @inbounds for k in eachindex($es)
                $ok = $chk($es[k], state₀, true)
                $vs[k] = $ok
                $anyok |= $ok
            end
            $anyok || return false
        end)
    end
    push!(body.args, :(return true))
    return body
end

"""
    _candidates_satisfy_check(apply, elems, candidates) -> Bool

Whether every candidate already passes the check of the dimension that produced it, making
that dimension's per-state re-test pure overhead. Requires the candidates to come from an
exact [`SymBasis.SymGroups._candidate_states`](@ref) enumeration (not the `Bᴺ` fallback) and
that dimension to hold a single element.

Also requires `apply_Ns`, which is easy to miss: the check is evaluated against the
*transformed* state, so the candidate set's provenance only carries over when the
transformation is the identity.
"""
@inline function _candidates_satisfy_check(apply, elems, candidates)
    return candidates !== nothing && length(elems) == 1 && apply === apply_Ns
end

# Nested scan over the valid part of the cycle product, reusing partial applications: the
# dim-1 transformation of `state₀` is computed once and shared by all combinations of the
# later dimensions. At the leaf the fully transformed state feeds the orbit dedup and, when it
# lands back on `state₀`, appends its element indices to `stab`; an early return unwinds the
# whole nest when a valid cycle maps `state₀` below itself. Generated so all `D` loops are
# emitted explicitly (a `Base.tail` recursion over tuples of vectors cannot be inlined and
# allocates per state).
#
# Phases are resolved from `stab` only after the nest completes, so candidates that abort
# never pay for one. That matters because the identity is the first leaf visited and fixes
# every state, making the phase otherwise unavoidable for all of them. `stab` is in leaf
# order, so `F` accumulates exactly as it would have inline and the result is bit-identical.
# A `Val`-indexed recursion over the levels was measured too: for `D = 2` it is slightly
# faster, but from `D = 3` on inference gives up and it boxes per state, so the nest stays
# generated.
@generated function _scan_product(
    applys::NTuple{D,Any}, phases::NTuple{D,Any}, elems::NTuple{D,Any},
    valid::NTuple{D,Any}, factors, state₀, F₀, dedup::_OrbitDedup,
    stab::Vector{NTuple{D,Int}},
) where {D}
    ks = [Symbol(:k_, i) for i in 1:D]
    sts = [Symbol(:state_, i) for i in 0:D]
    els = [Symbol(:elem_, i) for i in 1:D]

    body = quote
        _dedup_insert!(dedup, $(sts[D+1]).value)
        if isless($(sts[D+1]), state₀)
            return (zero(F), true)
        elseif $(sts[D+1]) == state₀
            n_stab += 1
            @inbounds stab[n_stab] = ($(ks...),)
        end
    end

    for i in D:-1:1
        es, vs, a = gensym(:es), gensym(:vs), gensym(:a)
        body = quote
            $es = elems[$i]
            $vs = valid[$i]
            $a = applys[$i]
            @inbounds for $(ks[i]) in eachindex($es)
                $vs[$(ks[i])] || continue
                $(els[i]) = $es[$(ks[i])]
                $(sts[i+1]) = $a($(els[i]), $(sts[i]))
                $body
            end
        end
    end

    return quote
        $(sts[1]) = state₀
        F = F₀
        n_stab = 0
        $body
        @inbounds for t in 1:n_stab
            ksel = stab[t]
            # Splatted rather than `ntuple(i -> ...)`: a closure in a `@generated` function's
            # returned AST is rejected as impure.
            es = ($([:(elems[$i][ksel[$i]]) for i in 1:D]...),)
            # `factors` has the shape of the cycle product (checked by the `CombSymGroup`
            # constructor) and `ksel` indexes the per-dimension elements, so it is in range.
            F += factors[ksel...] *
                 last(_apply_phase_all(applys, phases, es, state₀, true))
        end
        return (F, false)
    end
end

const _WORK_PER_CHUNK = 256

# Split a scan range into chunks for `Threads.@spawn`. Oversubscribing to ~4 chunks per thread
# balances an uneven density of valid states across the range, but it only pays once there is
# enough work to amortize the extra spawns: a scan that finishes in microseconds loses more to
# task overhead than it gains. The relevant measure is total work, not the number of
# candidates -- each candidate is scanned against every cycle of the group -- so the chunk
# count is driven by `n * n_cycles` and floored at one chunk per thread.
function _chunk_length(n::Integer, n_cycles::Integer, nthreads::Integer)
    n_chunks = clamp(cld(n * n_cycles, _WORK_PER_CHUNK), nthreads, 4 * nthreads)
    return max(1, cld(n, n_chunks))
end

# Below this much work (`n * n_cycles`) a scan runs on the calling thread as a single chunk:
# a spawned task plus its `fetch` costs on the order of ten microseconds, which dwarfs a scan
# that itself takes microseconds. A candidate-cycle pair costs from a few to some tens of
# nanoseconds depending on the symmetry, so this bound keeps the serial scan below the spawn
# cost for any of them. With one thread there is nothing to overlap, so it is always serial.
const _SERIAL_WORK = 1 << 10

# Apply `scan` to consecutive chunks of `items` and return the per-chunk results in order,
# on the calling thread when the work is small (or there is a single thread) and on one task
# per chunk otherwise. Either way the chunks are the pieces `Iterators.partition` yields, so
# `scan` sees a single chunk type and the results are ordered identically.
function _scan_chunks(
    scan, items, n_cycles::Integer; serial_work::Integer=_SERIAL_WORK
)
    n = length(items)
    nthreads = Threads.nthreads()
    if nthreads == 1 || n * n_cycles < serial_work
        return map(scan, Iterators.partition(items, max(1, n)))
    end
    chunk_len = _chunk_length(n, n_cycles, nthreads)
    tasks = map(chunk -> Threads.@spawn(scan(chunk)), Iterators.partition(items, chunk_len))
    return fetch.(tasks)
end

# Concatenate the `(states, norms)` pairs `_scan_chunks` produced for `basis`.
function _join_chunks(
    results, ::Type{S}, ::Type{N}
)::Tuple{Vector{S},Vector{N}} where {S,N}
    isempty(results) && return S[], N[]
    length(results) == 1 && return results[1][1], results[1][2]
    return vcat((r[1] for r in results)...), vcat((r[2] for r in results)...)
end

_convert_norms(::Type{T_n}, norms::Vector{T_n}) where {T_n} = norms
function _convert_norms(::Type{T_n}, norms::Vector) where {T_n}
    all(<=(typemax(T_n)), norms) || throw(
        ArgumentError("the norms do not fit in $T_n")
    )
    return convert(Vector{T_n}, norms)
end

function _basis_impl_csg(
    all_bints::Union{BaseIntRange{T,B},AbstractVector{BaseInt{T,B}}},
    csg::CombSymGroup,
    dim_elems::Tuple,
    F₀::T_F,
    ::Type{T_n},
    skip_dim::Val,
) where {T,B,T_F<:Number,T_n}
    norm_tolerance = _norm_tolerance(real(T_F))
    n_cycles = length(csg.cycles)
    checks = csg.check
    applys = csg.apply
    phases = csg.phase
    factors = csg.factors
    D = length(dim_elems)

    results = _scan_chunks(all_bints, n_cycles) do chunk
        local_norms = real(T_F)[]
        local_states = BaseInt{T,B}[]
        sizehint!(local_norms, length(chunk) ÷ n_cycles + 4)
        sizehint!(local_states, length(chunk) ÷ n_cycles + 4)
        valid = map(es -> Vector{Bool}(undef, length(es)), dim_elems)
        dedup = _OrbitDedup(T, n_cycles)
        # Reused across states; an orbit cannot fix `state₀` more often than it has
        # elements, so `n_cycles` is a hard bound on the stabilizer size.
        stab = Vector{NTuple{D,Int}}(undef, n_cycles)

        for state₀ in chunk
            _fill_valid!(valid, checks, dim_elems, state₀, skip_dim) || continue

            _dedup_reset!(dedup)
            local_F, aborted = _scan_product(
                applys, phases, dim_elems, valid, factors, state₀, F₀, dedup, stab
            )
            aborted && continue

            norm₀ = dedup.count * abs2(local_F)
            if norm₀ > norm_tolerance
                push!(local_norms, norm₀)
                push!(local_states, state₀)
            end
        end

        (local_states, local_norms)
    end

    states, norms = _join_chunks(results, BaseInt{T,B}, real(T_F))

    # Ascending by construction: ordered scan + order-preserving chunk concatenation.
    return Basis(states, _convert_norms(T_n, norms), csg)
end

function _basis_impl(
    all_bints::Union{BaseIntRange{T,B},AbstractVector{BaseInt{T,B}}},
    n_cycles::Int,
    sg::AbstractSymmetryGroup,
    F₀::T_F,
    ::Type{T_n},
    get_temp_state,
    get_phase,
) where {T,B,T_F<:Number,T_n}
    norm_tolerance = _norm_tolerance(real(T_F))
    results = _scan_chunks(all_bints, n_cycles) do chunk
        local_norms = real(T_F)[]
        local_states = BaseInt{T,B}[]
        sizehint!(local_norms, length(chunk) ÷ n_cycles + 4)
        sizehint!(local_states, length(chunk) ÷ n_cycles + 4)
        local_F = F₀
        dedup = _OrbitDedup(T, n_cycles)
        # Reused across states; the stabilizer cannot be larger than the group.
        stab = Vector{Int}(undef, n_cycles)

        for state₀ in chunk
            _dedup_reset!(dedup)
            n_stab = 0
            aborted = false

            @inbounds for idx in 1:n_cycles
                is_valid_state, temp_state = get_temp_state(idx, state₀)

                if is_valid_state
                    _dedup_insert!(dedup, temp_state.value)

                    if isless(temp_state, state₀)
                        aborted = true
                        break
                    elseif temp_state == state₀
                        # Record the stabilizer element; its phase is only worth
                        # computing if the scan gets past every abort below.
                        n_stab += 1
                        stab[n_stab] = idx
                    end
                end
            end

            aborted && continue

            local_F = F₀
            @inbounds for t in 1:n_stab
                idx = stab[t]
                local_F += sg.factors[idx] * get_phase(idx, state₀)
            end

            norm₀ = dedup.count * abs2(local_F)
            if norm₀ > norm_tolerance
                push!(local_norms, norm₀)
                push!(local_states, state₀)
            end
        end

        (local_states, local_norms)
    end

    states, norms = _join_chunks(results, BaseInt{T,B}, real(T_F))

    # `all_bints` is scanned in ascending order (a range, or a pre-sorted candidate
    # vector) and chunk concatenation preserves that order, so the output is already
    # sorted and `is_sorted` needs no extra work.
    return Basis(states, _convert_norms(T_n, norms), sg)
end

_norm_tolerance(::Type{R}) where {R<:AbstractFloat} = eps(R)
_norm_tolerance(::Type{R}) where {R<:Real} = zero(R)

# Real type the factor type of `sg` is promoted with for the norms of a basis.
_default_norm_type(sg::SymGroup) = _is_identity(sg.apply) ? Bool : Float64
_default_norm_type(csg::CombSymGroup) = all(_is_identity, csg.apply) ? Bool : Float64

function _deprecate_norm_type(norm_type::Union{Type,Nothing})
    norm_type === nothing || Base.depwarn(
        "the keyword argument `norm_type` of `basis` is deprecated and has no effect, " *
        "the type of the norms follows from the symmetry group.",
        :basis,
    )
    return nothing
end

function _check_norms_fit(::Type{T_F}, n_cycles::Integer) where {T_F}
    R = real(T_F)
    R <: Integer && isbitstype(R) || return nothing
    typemax(R) >= n_cycles^2 || throw(
        ArgumentError(
            "the norms of a symmetry group with $n_cycles elements can overflow $R"
        ),
    )
    return nothing
end

"""
    basis(
        dofo::DoFObject{B,T_s,T},
        N::Integer,
        sg::SymGroup{B,T_s,T};
        norm_type::Union{Type,Nothing}=nothing,
        is_sorted::Bool=false
    ) where {T,B,T_s}

Generates the symmetry-resolved basis for a DoF-object under the action of a symmetry group.

The type of the norms follows from `sg`, see [`normtype`](@ref): it is the real type of
the factor type of `sg` promoted with `Bool` if no element of `sg` changes a state, as
all norms are then assumed to be one, and with `Float64` otherwise.

# Arguments
- `dofo::`[`SymBasis.DoFObjects.DoFObject`](@ref)`{B,T_s,T}`: The DoF-object for which
    the basis is to be generated.
- `N::Integer`: The number of sites.
- `sg::`[`SymBasis.SymGroups.SymGroup`](@ref)`{B,T_s,T}`: The symmetry group to be
    resolved.

# Keyword Arguments
- `norm_type::Union{Type,Nothing}=nothing`: Deprecated and has no effect.
- `is_sorted::Bool=false`: Retained for backwards compatibility and has no effect: the
    states are enumerated in ascending order, so the returned basis is always sorted.

# Returns
- [`SymBasis.Bases.Basis`](@ref): The generated symmetry-resolved basis.

Throws an `ArgumentError` if a norm does not fit in the type of the norms.
"""
function basis(
    ::DoFObject{B,T_s,T},
    N::Integer,
    sg::SymGroup{B,T_s,T};
    norm_type::Union{Type,Nothing}=nothing,
    is_sorted::Bool=false,
) where {T,B,T_s}
    _deprecate_norm_type(norm_type)
    T_F = _basis_factortype(_default_norm_type(sg), sg)
    T_n = real(T_F)
    F₀ = zero(Base.promote_op(+, T_F, T_F))
    _check_norms_fit(typeof(F₀), length(sg.cycles))
    c = true
    candidates = _candidate_states(sg.check, sg.cycles, BaseInt{T,B}, N)
    all_bints =
        candidates === nothing ?
        (BaseInt{T,B}(0):BaseInt{T,B}(_max_value(T, Val(B), N))) :
        candidates

    # Kept separate from `get_temp_state` so `_basis_impl` can call it only for the cycles
    # that actually fix `state₀`; `sg.phase` is a pure function of `(cycle, state)`, so the
    # deferred call sees exactly the arguments the eager one did.
    get_phase = (idx, state₀) -> sg.phase(sg.cycles[idx], state₀)

    # Branching, rather than picking a closure with `?:`, keeps each call type-stable.
    if _candidates_satisfy_check(sg.apply, sg.cycles, candidates)
        return _basis_impl(
            all_bints, length(sg.cycles), sg, F₀, T_n,
            (idx, state₀) -> (true, sg.apply(sg.cycles[idx], state₀)),
            get_phase,
        )
    end

    get_temp_state = (idx, state₀) -> begin
        cycleᵢ = sg.cycles[idx]
        temp_state = sg.apply(cycleᵢ, state₀)
        (sg.check(cycleᵢ, temp_state, c), temp_state)
    end

    return _basis_impl(
        all_bints,
        length(sg.cycles),
        sg,
        F₀,
        T_n,
        get_temp_state,
        get_phase,
    )
end

"""
    basis(
        dofo::DoFObject{B,T_s,T},
        N::Integer,
        csg::CombSymGroup{B,T_s,T};
        norm_type::Union{Type,Nothing}=nothing,
        is_sorted::Bool=false
    ) where {T,B,T_s}

Generates the symmetry-resolved basis for a DoF-object under the action of a combined
    symmetry group.

The type of the norms follows from `csg`, see [`normtype`](@ref): it is the real type of
the factor type of `csg` promoted with `Bool` if no element of `csg` changes a state, as
all norms are then assumed to be one, and with `Float64` otherwise.

# Arguments
- `dofo::`[`SymBasis.DoFObjects.DoFObject`](@ref)`{B,T_s,T}`: The DoF-object for which
    the basis is to be generated.
- `N::Integer`: The number of sites.
- `csg::`[`SymBasis.SymGroups.CombSymGroup`](@ref)`{B,T_s,T}`: The combined symmetry
    group to be resolved.

# Keyword Arguments
- `norm_type::Union{Type,Nothing}=nothing`: Deprecated and has no effect.
- `is_sorted::Bool=false`: Retained for backwards compatibility and has no effect: the
    states are enumerated in ascending order, so the returned basis is always sorted.

# Returns
- [`SymBasis.Bases.Basis`](@ref): The generated symmetry-resolved basis.

Throws an `ArgumentError` if a norm does not fit in the type of the norms.
"""
function basis(
    ::DoFObject{B,T_s,T},
    N::Integer,
    csg::CombSymGroup{B,T_s,T};
    norm_type::Union{Type,Nothing}=nothing,
    is_sorted::Bool=false,
) where {T,B,T_s}
    _deprecate_norm_type(norm_type)
    T_F = _basis_factortype(_default_norm_type(csg), csg)
    T_n = real(T_F)
    F₀ = zero(Base.promote_op(+, T_F, T_F))
    _check_norms_fit(typeof(F₀), length(csg.cycles))

    # An empty constituent sector (e.g. an unreachable total magnetization) leaves the
    # whole cycle product empty. There are then no basis states, and the enumeration
    # below would index into a zero-sized dimension. This mirrors the single-`SymGroup`
    # path, where an empty candidate set already yields an empty basis.
    isempty(csg.cycles) && return Basis(BaseInt{T,B}[], T_n[], csg)

    # Per-dimension distinct symmetry elements, recovered once from the cycle product.
    dim_elems = _dim_elements(csg.cycles)

    # Use the smallest directly-enumerable sector among the dimensions (if any); the
    # remaining dimensions' checks still run on every candidate, so any superset of the
    # valid states gives an identical basis.
    candidates = nothing
    cand_dim = 0
    for i in 1:ndims(csg.cycles)
        candᵢ = _candidate_states(csg.check[i], dim_elems[i], BaseInt{T,B}, N)
        if candᵢ !== nothing &&
            (candidates === nothing || length(candᵢ) < length(candidates))
            candidates = candᵢ
            cand_dim = i
        end
    end
    all_bints =
        candidates === nothing ?
        (BaseInt{T,B}(0):BaseInt{T,B}(_max_value(T, Val(B), N))) :
        candidates

    # `Val` so `_fill_valid!` can drop the skipped dimension's loop at compile time.
    skip_dim =
        (
            cand_dim != 0 && _candidates_satisfy_check(
                csg.apply[cand_dim], dim_elems[cand_dim], candidates)
        ) ? cand_dim : 0

    return _basis_impl_csg(
        all_bints, csg, dim_elems, F₀, T_n, Val(skip_dim)
    )
end

"""
    is_commutative(b::Basis, csg::CombSymGroup)

Checks whether the given symmetries commute with each other in the given basis.

# Arguments
- `b::`[`SymBasis.Bases.Basis`](@ref): The basis to be checked.
- `csg::`[`SymBasis.SymGroups.CombSymGroup`](@ref): The combined symmetry group under which
    the basis states are expected to be consistent.

# Returns
- `Bool`: Returns `true` if the basis states are consistent under the action of the combined
    symmetry group, and `false` otherwise.
"""
function is_commutative(b::Basis, csg::CombSymGroup)
    if b.sg != csg
        @warn "The symmetry group of the basis does not match the provided combined symmetry group."
    end

    ndims_cycles = csg.cycles |> ndims
    # Distinct elements per dimension: the flattened cycle product repeats each
    # (element i, element j) pair many times, and only the pair matters here.
    dim_elems = _dim_elements(csg.cycles)
    state_indices = eachindex(basis_states(b))
    # Each state is checked against the whole cycle product, so `n * n_pairs` badly
    # underestimates the work here: no size-based serial cut-off, only the single thread one.
    results = _scan_chunks(
        state_indices, ndims_cycles * (ndims_cycles - 1) ÷ 2; serial_work=0
    ) do chunk
        ok = true
        for i in 1:ndims_cycles, j in (i+1):ndims_cycles
            # Function barrier: resolve the per-dimension functions and element
            # vectors once per dimension pair instead of on every inner iteration
            # (indexing a heterogeneous tuple with a runtime index is type-unstable).
            ok = _commutes_pair(
                basis_states(b), chunk, csg,
                csg.apply[i], csg.phase[i], dim_elems[i],
                csg.apply[j], csg.phase[j], dim_elems[j],
            )
            ok || break
        end
        ok
    end

    # All chunks must commute
    return all(results)
end

function _commutes_pair(
    states, chunk, csg,
    applyᵢ, phaseᵢ, elemsᵢ,
    applyⱼ, phaseⱼ, elemsⱼ,
)
    @inbounds for s_idx in chunk
        test_state = states[s_idx]
        for eᵢ in elemsᵢ, eⱼ in elemsⱼ
            # Apply symmetry i then j
            phase_i = phaseᵢ(eᵢ, test_state)
            state_ij = applyᵢ(eᵢ, test_state)
            phase_j = phaseⱼ(eⱼ, state_ij)
            state_ij = applyⱼ(eⱼ, state_ij)
            state_ij, factor_ij = representative(state_ij, csg)
            factor_ij *= phase_i * phase_j

            # Apply symmetry j then i
            phase_j = phaseⱼ(eⱼ, test_state)
            state_ji = applyⱼ(eⱼ, test_state)
            phase_i = phaseᵢ(eᵢ, state_ji)
            state_ji = applyᵢ(eᵢ, state_ji)
            state_ji, factor_ji = representative(state_ji, csg)
            factor_ji *= phase_i * phase_j

            if state_ij != state_ji || !(factor_ij ≈ factor_ji)
                return false
            end
        end
    end
    return true
end

"""
    is_commutative(b::Basis)

Checks whether the symmetries in the basis commute with each other.

# Arguments
- `b::`[`SymBasis.Bases.Basis`](@ref): The basis to be checked.

# Returns
- `Bool`: Returns `true` if the symmetries in the basis commute with each other, and `false`
otherwise.
"""
function is_commutative(b::Basis)
    return is_commutative(b, b.sg)
end

# A basis without a symmetry group, or with a single `SymGroup` (one cyclic generator),
# has nothing that could fail to commute. Without these methods `is_commutative(b)` threw a
# `MethodError` for such bases.
is_commutative(::Basis, ::Union{Nothing,SymGroup}) = true

"""
    representative(
        state::SymBasis.DigitBase.BaseInt{T,B},
        sg::SymGroup{B,<:Any,T}
    ) where {T,B}

Finds the representative state and corresponding factor for a given state under the action
of a symmetry group.

# Arguments
- `state::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The state for which the
    representative is to be found.
- `sg::`[`SymBasis.SymGroups.SymGroup`](@ref)`{B,<:Any,T}`: The symmetry group.

# Returns
- `rep_state::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The representative state.
- `rep_fac`: The corresponding factor associated with the representative state, of type
    [`SymBasis.SymGroups.factortype`](@ref)`(sg)`.
"""
function representative(
    state::BaseInt{T,B},
    sg::SymGroup{B,<:Any,T},
) where {T,B}
    n_cycles = length(sg.cycles)

    id_rep_state = first(eachindex(sg.cycles))
    rep_state = sg.apply(sg.cycles[id_rep_state], state)

    @inbounds for idx in 2:n_cycles
        temp_state = sg.apply(sg.cycles[idx], state)

        if isless(temp_state, rep_state)
            id_rep_state = idx
            rep_state = temp_state
        end
    end

    # Only the winning cycle's phase survives, so it is evaluated once here instead of once
    # per cycle above. `sg.phase` is a pure function of `(cycle, state)` and the comparison
    # stays strict, so the same cycle wins and the factor is unchanged.
    rep_phase = sg.phase(sg.cycles[id_rep_state], state)
    rep_fac = rep_phase * sg.factors[id_rep_state]

    return rep_state, convert(factortype(sg), rep_fac)
end

"""
    representative(
        state::SymBasis.DigitBase.BaseInt{T,B},
        csg::CombSymGroup{B,<:Any,T}
    ) where {T,B}

Finds the representative state and corresponding factor for a given state under the action
of a combined symmetry group.

# Arguments
- `state::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The state for which the
    representative is to be found.
- `csg::`[`SymBasis.SymGroups.CombSymGroup`](@ref)`{B,<:Any,T}`: The combined symmetry
    group.

# Returns
- `rep_state::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The representative state.
- `rep_fac`: The corresponding factor associated with the representative state, of type
    [`SymBasis.SymGroups.factortype`](@ref)`(csg)`.
"""
function representative(
    state::BaseInt{T,B},
    csg::CombSymGroup{B,<:Any,T},
) where {T,B}
    n_cycles = length(csg.cycles)

    # Flat scan over the cycle product: unlike `basis`, this is called once per state
    # (e.g. per Hamiltonian matrix element), so there is nothing to amortize the setup of
    # a per-dimension nested scan against.
    rep_state = _apply_all(csg.apply, csg.cycles[1], state)
    id_rep_state = 1

    @inbounds for idx in 2:n_cycles
        temp_state = _apply_all(csg.apply, csg.cycles[idx], state)

        if isless(temp_state, rep_state)
            id_rep_state = idx
            rep_state = temp_state
        end
    end

    # As in the `SymGroup` method: scan with `apply` alone, then pay for the phase chain
    # once, for the cycle that actually won.
    _, rep_phase = @inbounds _apply_phase_all(
        csg.apply, csg.phase, csg.cycles[id_rep_state], state, one(eltype(csg.factors))
    )
    rep_fac = rep_phase * csg.factors[id_rep_state]

    return rep_state, convert(factortype(csg), rep_fac)
end

"""
    representative(state::TB, basis::Basis{TB,<:Any,Ts}) where {TB<:BaseInt,Ts}

Finds the representative state and corresponding factor for a given state under the action
of the symmetry group associated with the provided basis.

# Arguments
- `state::TB`: The [`SymBasis.DigitBase.BaseInt`](@ref) state for which the representative
    is to be found.
- `basis::`[`SymBasis.Bases.Basis`](@ref)`{TB,<:Any,Ts}`: The basis containing the symmetry
    group.

# Returns
- `rep_state::TB`: The representative state.
- `rep_fac`: The corresponding factor associated with the representative state, of type
    [`SymBasis.SymGroups.factortype`](@ref)`(basis)`. It is one for a basis without a
    symmetry group.
"""
function representative(state::TB, basis::Basis{TB,<:Any,Ts}) where {TB<:BaseInt,Ts}
    Ts === Nothing && return state, one(factortype(basis))
    rep_state, rep_fac = representative(state, basis.sg)
    return rep_state, convert(factortype(basis), rep_fac)
end
