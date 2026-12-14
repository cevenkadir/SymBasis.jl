using Test
using SymBasis

@testset "Tests for BaseIntRange" begin
    @testset "Construction of BaseIntRange" begin
        r1 = BaseIntRange(bi"0"2, bi"1"2, bi"11"2)
        @test first(r1) == bi"0"2
        @test step(r1) == 1
        @test last(r1) == bi"11"2

        r2 = BaseIntRange(bi"5"10, bi"1"10, bi"10"10)
        @test first(r2) == bi"5"10
        @test step(r2) == 1
        @test last(r2) == bi"10"10

        r3 = BaseIntRange(bi"1"4, bi"2"4, bi"100"4)
        @test first(r3) == bi"1"4
        @test step(r3) == 2
        @test last(r3) == bi"33"4

        @test_throws ArgumentError BaseIntRange(bi"0"4, bi"0"4, bi"1"4)
    end

    @testset "Base.:(:)" begin
        r1 = bi"0"2:bi"11"2
        @test first(r1) == bi"0"2
        @test step(r1) == 1
        @test last(r1) == bi"11"2

        r2 = bi"5"10:bi"1"10:bi"10"10
        @test first(r2) == bi"5"10
        @test step(r2) == 1
        @test last(r2) == bi"10"10

        # "40"5 (=20) is not reachable from 1 in steps of 2, so the constructor snaps `last`
        # down to the nearest reachable value, "34"5 (=19), exactly as `Base` ranges do
        # (e.g. `last(1:2:20) == 19`).
        r3 = bi"1"5:bi"2"5:bi"40"5
        @test first(r3) == bi"1"5
        @test step(r3) == 2
        @test last(r3) == bi"34"5
        @test last(r3) == bi"34"5

        # Base-2 case matching the reported issue: 0:2:7 must not keep an unreachable
        # "111" (=7) as its last element -- the reachable value is "110" (=6).
        r4 = bi"0"2:bi"10"2:bi"111"2
        @test last(r4) == bi"110"2
        @test last(r4) == bi"110"2

        @test_throws ArgumentError bi"1"4:bi"0"4
        @test_throws ArgumentError bi"1"4:bi"1"4:bi"0"4
        @test_throws ArgumentError BaseIntRange(bi"1"4, bi"1"4, bi"0"4)
        @test_throws ArgumentError bi"0"4:bi"0"4:bi"1"4
    end

    @testset "promotion of the value types" begin
        narrow = BaseInt{UInt8,3}(1)
        wide = BaseInt{UInt64,3}(7)
        stride = BaseInt{UInt16,3}(2)

        for r in (narrow:wide, narrow:stride:wide, BaseIntRange(narrow, stride, wide))
            @test r isa BaseIntRange{UInt64,3}
            @test first(r) === BaseInt{UInt64,3}(1)
            @test last(r) === wide
            @test step(r) isa UInt64
        end
        @test narrow:wide == BaseInt{UInt64,3}.(1:7)
        @test narrow:stride:wide == BaseInt{UInt64,3}.(1:2:7)
        @test @inferred(narrow:wide) isa BaseIntRange{UInt64,3}
        @test @inferred(narrow:stride:wide) isa BaseIntRange{UInt64,3}

        other_base = BaseInt{UInt64,2}(7)
        @test_throws ErrorException narrow:other_base
        @test_throws ErrorException narrow:stride:other_base
        @test_throws ErrorException BaseIntRange(narrow, stride, other_base)
    end

    @testset "integer and BaseInt steps" begin
        a, b = BaseInt{UInt8,3}(1), BaseInt{UInt8,3}(8)
        for s in (2, 0x02, big(2), BaseInt{UInt8,3}(2))
            for r in (a:s:b, BaseIntRange(a, s, b))
                @test r isa BaseIntRange{UInt8,3}
                @test step(r) === 0x02
                @test r == BaseInt{UInt8,3}.(1:2:7)
            end
            @test @inferred(a:s:b) == @inferred(BaseIntRange(a, s, b))
        end

        wide_step = BaseInt{UInt16,3}(2)
        @test step(a:wide_step:b) === 0x0002
        @test eltype(a:wide_step:b) == BaseInt{UInt16,3}

        @test_throws ArgumentError a:0:b
        @test_throws ArgumentError a:-1:b
        @test_throws ArgumentError BaseIntRange(a, -1, b)
        @test_throws InexactError a:256:b
        @test_throws ErrorException a:BaseInt{UInt8,2}(2):b
    end

    @testset "Base.length for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        @test length(r1) == 4

        r2 = bi"3"4:bi"1"4:bi"20"4
        @test length(r2) == 6

        r3 = bi"3"7:bi"2"7:bi"100"7
        @test length(r3) == 24

        r4 = bi"1"2:bi"1"2
        @test length(r4) == 1
    end

    @testset "Base.collect for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        collected1 = collect(r1)
        expected1 = [bi"0"2, bi"1"2, bi"10"2, bi"11"2]
        @test collected1 == expected1

        r2 = bi"5"10:bi"1"10:bi"10"10
        collected2 = collect(r2)
        expected2 = [bi"5"10, bi"6"10, bi"7"10, bi"8"10, bi"9"10, bi"10"10]
        @test collected2 == expected2

        r3 = bi"1"2:bi"10"2:bi"1001"2
        collected3 = collect(r3)
        expected3 = [bi"1"2, bi"11"2, bi"101"2, bi"111"2, bi"1001"2]
        @test collected3 == expected3
    end

    @testset "Base.show for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        io1 = IOBuffer()
        show(io1, r1)
        output1 = String(take!(io1))
        @test output1 == "(0)₂:1:(11)₂"

        r2 = bi"15"10:bi"1"10:bi"20"10
        io2 = IOBuffer()
        show(io2, r2)
        output2 = String(take!(io2))
        @test output2 == "(15)₁₀:1:(20)₁₀"

        r3 = bi"3"7:bi"2"7:bi"100"7
        io3 = IOBuffer()
        show(io3, r3)
        output3 = String(take!(io3))
        @test output3 == "(3)₇:2:(100)₇"
    end

    @testset "Base.iterate for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        map(x -> x, r1) == [bi"0"2, bi"1"2, bi"10"2, bi"11"2] || @test false

        r2 = bi"100"3:bi"10"3:bi"200"3
        map(x -> x, r2) == [bi"100"3, bi"110"3, bi"120"3, bi"200"3] || @test false
    end

    @testset "Base.getindex for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        @test r1[1] == bi"0"2
        @test r1[2] == bi"1"2
        @test r1[3] == bi"10"2
        @test r1[4] == bi"11"2

        r2 = bi"5"6:bi"2"6:bi"20"6
        @test r2[1] == bi"5"6
        @test r2[2] == bi"11"6
        @test r2[3] == bi"13"6
        @test r2[4] == bi"15"6
    end

    @testset "BaseIntRange as an AbstractVector" begin
        r = bi"1"4:bi"2"4:bi"33"4
        elements = [bi"1"4, bi"3"4, bi"11"4, bi"13"4, bi"21"4, bi"23"4, bi"31"4, bi"33"4]
        @test r isa AbstractVector{BaseInt{UInt64,4}}
        @test size(r) == (8,)
        @test axes(r) == (1:8,)
        @test r == elements
        @test hash(r) == hash(elements)
        @test [r[i] for i in eachindex(r)] == elements
        @test [x for x in r] == elements
        @test r[end] == last(r) == bi"33"4
        @test r[2:3] == elements[2:3]
        @test view(r, 2:3) == elements[2:3]
        @test reverse(r) == reverse(elements)
        @test map(x -> x.value, r) == [x.value for x in elements]
        @test collect(Iterators.partition(r, 3)) ==
            collect(Iterators.partition(elements, 3))
        @test bi"11"4 in r
        @test !(bi"10"4 in r)
        @test findfirst(==(bi"13"4), r) == 4
        @test searchsortedfirst(r, bi"20"4) == 5
        @test sort!(r) === r
        @test_throws BoundsError r[0]
        @test_throws BoundsError r[9]
        @test_throws BoundsError r[8:9]
        @test_throws Exception r[1] = bi"0"4

        # `last` not reachable from `first` in whole steps
        snapped = BaseIntRange(bi"1"4, bi"2"4, bi"100"4)
        @test snapped == elements
        @test [x for x in snapped] == elements
        @test last(snapped) == snapped[end] == bi"33"4

        @testset "range with more elements than typemax(Int)" begin
            n = UInt128(2)^70
            wide = BaseInt{UInt128,2}(0):BaseInt{UInt128,2}(n)
            @test @inferred(length(wide)) === n + 1
            @test firstindex(wide) === one(UInt128)
            @test lastindex(wide) === n + 1
            @test wide[1] == BaseInt{UInt128,2}(0)
            @test wide[n÷2+1] == BaseInt{UInt128,2}(n ÷ 2)
            @test wide[end] == last(wide)
            @test first(Iterators.partition(wide, 4)) == BaseInt{UInt128,2}.(0:3)
            @test_throws BoundsError wide[0]
            @test_throws BoundsError wide[n+2]

            stepped = BaseInt{UInt128,2}(1):BaseInt{UInt128,2}(4):BaseInt{UInt128,2}(n)
            @test length(stepped) === n ÷ 4
            @test stepped[end] == last(stepped) == BaseInt{UInt128,2}(n - 3)

            short = BaseInt{UInt128,2}(0):BaseInt{UInt128,2}(5)
            @test collect(short) == BaseInt{UInt128,2}.(0:5)
            @test short == BaseInt{UInt128,2}.(0:5)
            @test_throws ArgumentError short[true]
        end

        @testset "range up to typemax(T)" begin
            top = BaseInt{UInt8,2}(250):BaseInt{UInt8,2}(255)
            @test length(top) == 6
            @test [x.value for x in top] == 250:255
            @test top[6] == BaseInt{UInt8,2}(255)
            stepped = BaseInt{UInt8,2}(1):BaseInt{UInt8,2}(100):BaseInt{UInt8,2}(255)
            @test [x.value for x in stepped] == [1, 101, 201]
            full = BaseInt{UInt8,2}(0):BaseInt{UInt8,2}(255)
            @test @inferred(length(full)) === 256
            @test full[256] == BaseInt{UInt8,2}(255)
        end
    end

    @testset "base and valuetype for BaseIntRange" begin
        using SymBasis: base, valuetype

        r = BaseInt{UInt8,3}(1):BaseInt{UInt16,3}(7)
        @test base(r) == base(typeof(r)) == 3
        @test valuetype(r) == valuetype(typeof(r)) == UInt16
        @test @inferred(base(r)) == base(eltype(r))
        @test @inferred(valuetype(r)) == valuetype(eltype(r))
    end

    @testset "Base.eltype for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        @test eltype(r1) == BaseInt{UInt64,2}
        @test eltype(typeof(r1)) == BaseInt{UInt64,2}

        r2 = bi"5"10:bi"1"10:bi"10"10
        @test eltype(r2) == BaseInt{UInt64,10}
        @test eltype(typeof(r2)) == BaseInt{UInt64,10}

        r3 = bi"1"3:bi"2"3:bi"100"3
        @test eltype(r3) == BaseInt{UInt64,3}
    end

    @testset "Base.IteratorSize for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        @test Base.IteratorSize(typeof(r1)) == Base.HasLength()
        @test Base.IteratorSize(BaseIntRange{Int64,2}) == Base.HasLength()

        r2 = bi"5"10:bi"1"10:bi"10"10
        @test Base.IteratorSize(typeof(r2)) == Base.HasLength()
    end

    @testset "Base.IteratorEltype for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        @test Base.IteratorEltype(typeof(r1)) == Base.HasEltype()
        @test Base.IteratorEltype(BaseIntRange{Int64,2}) == Base.HasEltype()

        r2 = bi"5"10:bi"1"10:bi"10"10
        @test Base.IteratorEltype(typeof(r2)) == Base.HasEltype()

        r3 = bi"1"5:bi"2"5:bi"100"5
        @test Base.IteratorEltype(typeof(r3)) == Base.HasEltype()
    end

    @testset "Base.firstindex for BaseIntRange" begin
        r1 = bi"0"2:bi"11"2
        @test firstindex(r1) == 1

        r2 = bi"5"10:bi"1"10:bi"10"10
        @test firstindex(r2) == 1

        r3 = bi"1"3:bi"2"3:bi"100"3
        @test firstindex(r3) == 1

        r4 = bi"1"2:bi"1"2
        @test firstindex(r4) == 1

        # Test that firstindex is consistent with getindex
        r6 = bi"10"7:bi"2"7:bi"50"7
        @test firstindex(r6) == 1
        @test r6[firstindex(r6)] == first(r6)
    end
end
