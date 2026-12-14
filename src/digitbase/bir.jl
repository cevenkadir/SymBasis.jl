"""
    BaseIntRange{T<:Integer,B}

A range of `SymBasis.DigitBase.BaseInt{T,B}` numbers with specified first, step, and last
elements.

The range is indexed with `Int`, or with `T` if `T` is wider than `Int`, so that every
element can be reached.

# Fields
- `first::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The first element of the range.
- `step::T`: The difference between the values of consecutive elements.
- `last::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The last element of the range.

The constructor `BaseIntRange(first, step, last)` promotes `first` and `last` to a common
value type `T`; they must have the same base. The `step` is an integer, which is converted to
`T`, or a [`SymBasis.DigitBase.BaseInt`](@ref) of the same base, which takes part in the
promotion and whose value is stored. If `last` is not reachable from `first` in whole steps,
the largest reachable value below it is stored instead. It throws an `ArgumentError` if
`step` is not positive or `first` is larger than `last`.
"""
struct BaseIntRange{T<:Integer,B} <: AbstractVector{BaseInt{T,B}}
    first::BaseInt{T,B}
    step::T
    last::BaseInt{T,B}

    function BaseIntRange(first::BaseInt, step::Integer, last::BaseInt)
        first, last = promote(first, last)
        if step <= 0
            throw(ArgumentError("step must be positive, got $step"))
        end
        if first.value > last.value
            throw(
                ArgumentError(
                    "first must not be larger than last, got $(first.value) and $(last.value)"
                ),
            )
        end
        T = valuetype(first)
        step = T(step)
        excess = (last.value - first.value) % step
        last = typeof(last)(last.value - excess)
        return new{T,base(first)}(first, step, last)
    end
end

function BaseIntRange(first::BaseInt, step::BaseInt, last::BaseInt)
    first, step, last = promote(first, step, last)
    return BaseIntRange(first, step.value, last)
end

function Base.show(io::IO, r::BaseIntRange)
    show(io, first(r))

    print(io, ':')

    print(io, step(r))

    print(io, ':')

    show(io, last(r))
    return nothing
end

Base.:(:)(a::BaseInt, b::BaseInt) = BaseIntRange(a, 1, b)
Base.:(:)(a::BaseInt, s::Union{Integer,BaseInt}, b::BaseInt) = BaseIntRange(a, s, b)

base(::Type{<:BaseIntRange{<:Any,B}}) where {B} = B
base(r::BaseIntRange) = base(typeof(r))

valuetype(::Type{<:BaseIntRange{T}}) where {T} = T
valuetype(r::BaseIntRange) = valuetype(typeof(r))

function Base.length(r::BaseIntRange)
    T = valuetype(r)
    I = isbitstype(T) && sizeof(T) <= sizeof(Int) ? Int : T
    return I((last(r).value - first(r).value) ÷ step(r)) + one(I)
end

Base.size(r::BaseIntRange) = (length(r),)
Base.IndexStyle(::Type{<:BaseIntRange}) = IndexLinear()

Base.iterate(r::BaseIntRange) = (first(r), first(r))

function Base.iterate(r::BaseIntRange, state::BaseInt)
    last(r).value - state.value < step(r) && return nothing

    next_state = eltype(r)(state.value + step(r))
    return (next_state, next_state)
end

function Base.collect(r::BaseIntRange)
    len = length(r)
    out = Vector{eltype(r)}(undef, len)

    cur = first(r).value
    step_val = step(r)
    @inbounds for i in 1:len
        out[i] = eltype(r)(cur)
        cur += step_val
    end
    return out
end

Base.eltype(::Type{<:BaseIntRange{T,B}}) where {T,B} = BaseInt{T,B}
Base.IteratorSize(::Type{<:BaseIntRange}) = Base.HasLength()
Base.IteratorEltype(::Type{<:BaseIntRange}) = Base.HasEltype()

Base.first(r::BaseIntRange) = r.first
Base.last(r::BaseIntRange) = r.last
Base.step(r::BaseIntRange) = r.step

@inline function Base.getindex(r::BaseIntRange, i::Integer)
    i isa Bool && throw(ArgumentError("invalid index: $i of type Bool"))

    T = eltype(r)
    @boundscheck checkbounds(r, i)
    offset = (i - 1) % valuetype(r)
    return T(first(r).value + offset * step(r))
end

Base.sort!(r::BaseIntRange) = r
