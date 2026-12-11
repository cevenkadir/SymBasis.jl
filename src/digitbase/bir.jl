"""
    BaseIntRange{T<:Integer,B}

A range of `SymBasis.DigitBase.BaseInt{T,B}` numbers with specified first, step, and last
elements.

# Fields
- `first::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The first element of the range.
- `step::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The step size between consecutive
    elements.
- `last::`[`SymBasis.DigitBase.BaseInt`](@ref)`{T,B}`: The last element of the range.
"""
struct BaseIntRange{T<:Integer,B}
    first::BaseInt{T,B}
    step::BaseInt{T,B}
    last::BaseInt{T,B}
end

function Base.show(io::IO, r::BaseIntRange)
    show(io, r.first)

    print(io, ':')

    show(io, r.step)

    print(io, ':')

    show(io, r.last)
    return nothing
end

function Base.:(:)(first::BaseInt{T,B}, last::BaseInt{T,B}) where {T,B}
    BaseIntRange{T,B}(first, BaseInt{T,B}(T(1)), last)
end

function Base.:(:)(
    a::BaseInt{T,B}, s::BaseInt{T,B}, b::BaseInt{T,B}
) where {T,B}
    s.value <= 0 && throw(ArgumentError("step must be positive, got $(s.value)"))

    # `first.value > last.value` is the canonical empty representation that `length`,
    # `iterate`, and `getindex` already treat as zero elements, so an empty range needs no
    # special case here beyond keeping `b` (rather than `a`) as `last`.
    a.value > b.value && return BaseIntRange{T,B}(a, s, b)

    # `b` need not itself be reachable from `a` by whole steps (e.g. `0:2:7`); snap it down
    # to the last value that is, exactly as `Base` ranges do (`last(0:2:7) == 6`), so every
    # other method can simply trust `r.last`.
    n = (b.value - a.value) ÷ s.value
    last_val = a.value + n * s.value
    return BaseIntRange{T,B}(a, s, BaseInt{T,B}(last_val))
end

function Base.length(r::BaseIntRange)
    a = r.first.value
    s = r.step.value
    b = r.last.value
    a > b && return 0

    n = (b - a) ÷ s + 1
    return Int(n)
end

function Base.iterate(r::BaseIntRange, state::BaseInt=r.first)
    state.value > r.last.value && return nothing

    next_state = eltype(r)(state.value + r.step.value)
    return (state, next_state)
end

function Base.collect(r::BaseIntRange)
    len = length(r)
    out = Vector{eltype(r)}(undef, len)

    cur = r.first.value
    step_val = r.step.value
    @inbounds for i in 1:len
        out[i] = eltype(r)(cur)
        cur += step_val
    end
    return out
end

function Base.eltype(::Type{<:BaseIntRange{T,B}}) where {T,B}
    return BaseInt{T,B}
end
Base.IteratorSize(::Type{<:BaseIntRange}) = Base.HasLength()
Base.IteratorEltype(::Type{<:BaseIntRange}) = Base.HasEltype()

Base.first(r::BaseIntRange) = r.first
Base.last(r::BaseIntRange) = r.last
Base.step(r::BaseIntRange) = r.step

Base.firstindex(::BaseIntRange) = 1
function Base.getindex(r::BaseIntRange{T,B}, x::Integer) where {T,B}
    new_val = r.first.value + (x - 1) * r.step.value
    new_val > r.last.value && throw(BoundsError(r, x))
    return BaseInt{T,B}(T(new_val))
end
