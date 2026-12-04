"""
    AbstractDoFSpec

An abstract type representing a specification for degrees of freedom (DoF) objects. Concrete
DoF specifications, such as [`SymBasis.DoFObjects.Spin`](@ref), are subtypes of this type.
"""
abstract type AbstractDoFSpec end

"""
    Spin <: SymBasis.DoFObjects.AbstractDoFSpec

A concrete type representing a quantum mechanical spin specification. The spin value `s` is
a rational number that can be either an integer or a half-integer, and it defines the local
degrees of freedom for the spin object.

# Constructor Arguments
- `s::Rational`: The spin value, which must be a positive rational number with a
    denominator of 1 or 2.

# Constructor Keyword Arguments
- `T::Type=UInt`: The underlying integer type for storage (default is `UInt`).
- `Ti::Type=Int`: The integer type used for indexing (default is `Int`).

# Returns
- `Spin`: A new `Spin` instance representing the specified spin.
"""
struct Spin <: AbstractDoFSpec
    s::Rational{Int}
    T::DataType
    Ti::DataType

    function Spin(s::Rational; T::Type=UInt, Ti::Type=Int)
        numerator(s) > 0 || throw(ArgumentError("Spin s must be positive, got $s"))
        (denominator(s) == 1 || denominator(s) == 2) ||
            throw(ArgumentError("Spin s must be an integer or half-integer, got $s"))

        return new(s, T, Ti)
    end
end

"""
    dof_object(type::Spin)

Constructs a `DoFObject` based on the provided
[`SymBasis.DoFObjects.Spin`](@ref) specification. The local degrees
of freedom are determined by the spin value `s`, which defines a range from `-s` to `s`.

# Arguments
- `type::Spin`: A [`SymBasis.DoFObjects.Spin`](@ref) specification that defines the spin
    value and associated types.

# Returns
- [`SymBasis.DoFObjects.DoFObject`](@ref): A DoF-object representing the degrees of freedom
    for the specified spin.
"""
function dof_object(type::Spin)
    ldof = (-type.s):type.s |> Tuple

    return DoFObject(:Spin, ldof; T=type.T, Ti=type.Ti)
end

"""
    Boson <: SymBasis.DoFObjects.AbstractDoFSpec

A concrete type representing a bosonic degree of freedom specification. This type defines
the maximum occupancy for each particle.

# Constructor Arguments
- `max_occupancy::Integer`: The maximum occupancy for each bosonic particle.

# Constructor Keyword Arguments
- `T::Type=UInt`: The underlying integer type for storage (default is `UInt`).
- `Ti::Type=Int`: The integer type used for indexing (default is `Int`).

# Returns
- `Boson`: A new `Boson` instance representing the specified bosonic degree of freedom.
"""
struct Boson <: AbstractDoFSpec
    max_occupancy::Int
    T::DataType
    Ti::DataType

    function Boson(max_occupancy::Integer; T::Type=UInt, Ti::Type=Int)
        max_occupancy > 0 ||
            throw(ArgumentError("max_occupancy must be positive, got $max_occupancy"))

        return new(max_occupancy, T, Ti)
    end
end

"""
    dof_object(type::Boson)

Constructs a `DoFObject` based on the provided [`SymBasis.DoFObjects.Boson`](@ref)
specification. The local degrees of freedom are determined by the maximum occupancy, which
defines a range from `0` to `max_occupancy`.

# Arguments
- `type::Boson`: A [`SymBasis.DoFObjects.Boson`](@ref) specification that defines the
    maximum occupancy, and associated types.

# Returns
- [`SymBasis.DoFObjects.DoFObject`](@ref): A DoF-object representing the degrees of freedom
    for the specified bosonic system.
"""
function dof_object(type::Boson)
    ldof = 0:type.max_occupancy |> Tuple

    return DoFObject(:Boson, ldof; T=type.T, Ti=type.Ti)
end

"""
    SpinlessFermion <: SymBasis.DoFObjects.AbstractDoFSpec

A concrete type representing a spinless fermionic degree of freedom specification. This type
defines a binary occupancy for each particle, where each site can be either occupied (1) or
unoccupied (0).

# Constructor Keyword Arguments
- `T::Type=UInt`: The underlying integer type for storage (default is `UInt`).
- `Ti::Type=Int`: The integer type used for indexing (default is `Int`).

# Returns
- `SpinlessFermion`: A new `SpinlessFermion` instance representing the specified spinless
    fermionic degree of freedom.
"""
struct SpinlessFermion <: AbstractDoFSpec
    T::DataType
    Ti::DataType

    function SpinlessFermion(; T::Type=UInt, Ti::Type=Int)
        return new(T, Ti)
    end
end

"""
    dof_object(type::SpinlessFermion)

Constructs a `DoFObject` based on the provided [`SymBasis.DoFObjects.SpinlessFermion`](@ref)
specification. The local degrees of freedom are binary, representing the occupation number of
each site, which can be either `0` (unoccupied) or `1` (occupied).

# Arguments
- `type::SpinlessFermion`: A [`SymBasis.DoFObjects.SpinlessFermion`](@ref) specification
    that defines the types for storage and indexing.

# Returns
- [`SymBasis.DoFObjects.DoFObject`](@ref): A DoF-object representing the degrees of freedom
    for the specified spinless fermionic system.
"""
function dof_object(type::SpinlessFermion)
    ldof = 0:1 |> Tuple

    return DoFObject(:SpinlessFermion, ldof; T=type.T, Ti=type.Ti)
end

"""
    SpinfulFermion <: SymBasis.DoFObjects.AbstractDoFSpec

A concrete type representing a spinful fermionic degree of freedom specification. The spin
value `s` is a rational number that can be either an integer or a half-integer (same
convention as [`SymBasis.DoFObjects.Spin`](@ref)), and `max_occupancy` bounds the number of
fermions allowed to simultaneously occupy a single site.

# Constructor Arguments
- `s::Rational`: The spin value, which must be a positive rational number with a
    denominator of 1 or 2.
- `max_occupancy::Integer`: The maximum number of fermions allowed per site.

# Constructor Keyword Arguments
- `T::Type=UInt`: The underlying integer type for storage (default is `UInt`).
- `Ti::Type=Int`: The integer type used for indexing (default is `Int`).

# Returns
- `SpinfulFermion`: A new `SpinfulFermion` instance representing the specified spinful
    fermionic degree of freedom.
"""
struct SpinfulFermion <: AbstractDoFSpec
    s::Rational{Int}
    max_occupancy::Int
    T::DataType
    Ti::DataType

    function SpinfulFermion(
        s::Rational, max_occupancy::Integer; T::Type=UInt, Ti::Type=Int
    )
        numerator(s) > 0 || throw(ArgumentError("Spin s must be positive, got $s"))
        (denominator(s) == 1 || denominator(s) == 2) ||
            throw(ArgumentError("Spin s must be an integer or half-integer, got $s"))

        return new(s, max_occupancy, T, Ti)
    end
end

"""
    dof_object(type::SpinfulFermion)

Constructs a `DoFObject` based on the provided [`SymBasis.DoFObjects.SpinfulFermion`](@ref)
specification. Each local digit encodes a *subset* of the occupied spin projections
`-s, ..., s` at a site (an empty subset means an unoccupied site), restricted to subsets of
size at most `max_occupancy`. Digits are ordered first by occupation count and then
lexicographically by projection value, e.g. for a spin-1/2 site with `max_occupancy = 2` the
four local digits are, in order: unoccupied, spin-down, spin-up, doubly occupied.

# Arguments
- `type::SpinfulFermion`: A [`SymBasis.DoFObjects.SpinfulFermion`](@ref) specification
    that defines the spin value, maximum occupancy, and associated types.

# Returns
- [`SymBasis.DoFObjects.DoFObject`](@ref): A DoF-object representing the degrees of freedom
    for the specified spinful fermionic system.
"""
function dof_object(type::SpinfulFermion)
    ms = (-type.s):type.s |> Vector
    ldof = Tuple(
        sort!(
            [
                [x for (i, x) in pairs(ms) if (b >> (i - 1)) & 1 == 1]
                for b in 0:((1<<length(ms))-1)
                if count_ones(b) <= type.max_occupancy
            ];
            by=v -> (length(v), Tuple(v)),
        ),
    )

    return DoFObject(:SpinfulFermion, ldof; T=type.T, Ti=type.Ti)
end

@deprecate dof_object(
    sym::Symbol, args...;
    kwargs...,
) dof_object(
    getfield(DoFObjects, sym)(args...;
        kwargs...),
)

@deprecate dof_object(
    sym::Val{:Spin}, args...;
    kwargs...,
) dof_object(
    Spin(args...; kwargs...)
)
