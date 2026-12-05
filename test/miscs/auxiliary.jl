using Test
using SymBasis
using SymBasis.Miscs

@testset "Testing auxiliary functions of Miscs..." begin
    @testset "combos_spin_sum" begin
        res1 = combos_spin_sum(1 // 2, 0, 4)
        @test length(res1) == 1
        @test res1[1] == (N0=2, N1=2, N=4)

        res2 = combos_spin_sum(1 // 2, 1 // 2, 8)
        @test length(res2) == 0

        res3 = combos_spin_sum(1 // 2, 2, 8)
        @test length(res3) == 1
        @test res3[1] == (N0=2, N1=6, N=8)

        res4 = combos_spin_sum(1 // 1, 0, 8)
        @test length(res4) == 5
        @test all(
            r == res4[id_r]
            for (id_r, r) in enumerate(
                [
                (N0=0, N1=8, N2=0, N=8),
                (N0=1, N1=6, N2=1, N=8),
                (N0=2, N1=4, N2=2, N=8),
                (N0=3, N1=2, N2=3, N=8),
                (N0=4, N1=0, N2=4, N=8),
            ]
            )
        )

        res5 = combos_spin_sum(3 // 2, 1 // 2, 5)
        @test length(res5) == 6
        @test all(
            [
            r == res5[id_r]
            for (id_r, r) in enumerate(
                [
                (N0=0, N1=2, N2=3, N3=0, N=5),
                (N0=0, N1=3, N2=1, N3=1, N=5),
                (N0=1, N1=0, N2=4, N3=0, N=5),
                (N0=1, N1=1, N2=2, N3=1, N=5),
                (N0=1, N1=2, N2=0, N3=2, N=5),
                (N0=2, N1=0, N2=1, N3=2, N=5),
            ]
            )
        ]
        )

    end

    @testset "perm_k" begin
        arr = [3, 1, 2]

        res0 = perm_k(arr, 0)
        @test length(res0) == 3
        @test res0 == collect(1:length(arr))

        res1 = perm_k(arr, 2)
        @test length(res1) == 3
        @test all(
            perm_k(arr, id_res) == res
            for (id_res, res) in enumerate(
                [
                [3, 1, 2],
                [2, 3, 1],
                [1, 2, 3],
            ]
            )
        )
    end

    @testset "perm_wrapper" begin
        using BitPermutations: BitPermutation
        perm = [3, 1, 2]

        # The wrapper must be parameterized on the *state* storage type, not on the
        # permutation vector's own (indexing) element type -- `apply_perm` only matches a
        # `BitPermutation{T}` against a `BaseInt{T,Ti,2}`.
        @test perm_wrapper(perm, 2, UInt16) isa BitPermutation{UInt16}
        @test perm_wrapper(perm, 2, UInt128) isa BitPermutation{UInt128}
        @test perm_wrapper(perm, 10, UInt16) == perm
    end

    @testset "AVX-512 backend on Julia 1.10" begin
        using BitPermutations: AVXCopyGather, BenesNetwork, GRPNetwork, bitpermute
        using Base.CoreLogging: NullLogger, with_logger

        perm = [3, 1, 2, 4, 5, 6, 7, 8]

        # Build the AVX-512 backend explicitly, so this exercises the replacement on any CPU.
        # Do not apply it: it is not safe to compile on Julia 1.10 with AVX512-BITALG.
        avx(U) = with_logger(NullLogger()) do
            BitPermutation{U}(AVXCopyGather, perm)
        end
        benes(U) = BitPermutation{U}(BenesNetwork, perm)

        for U in (UInt16, UInt32, UInt64)
            replaced = Miscs._without_avx_backend(avx(U))
            @test replaced isa BitPermutation{U}
            if VERSION < v"1.11"
                @test !(replaced.backend isa AVXCopyGather)
                @test replaced.backend isa (U === UInt16 ? BenesNetwork : GRPNetwork)
                @test bitpermute(U(0b1011), replaced) == bitpermute(U(0b1011), benes(U))
            else
                @test replaced.backend isa AVXCopyGather
            end
        end

        # Other backends and types are returned untouched.
        bp = benes(UInt64)
        @test Miscs._without_avx_backend(bp) === bp
    end

    @testset "BMI2 backend on LLVM 23" begin
        using BitPermutations: BenesNetwork, GRPNetwork, bitpermute
        using Base.CoreLogging: NullLogger, with_logger

        perm = [3, 1, 2, 4, 5, 6, 7, 8]

        # Build the BMI2 backend explicitly, so this exercises the replacement on any CPU.
        # Do not apply it: its intrinsics do not exist on LLVM 23.
        grp(U) = with_logger(NullLogger()) do
            BitPermutation{U}(GRPNetwork, perm)
        end
        benes(U) = BitPermutation{U}(BenesNetwork, perm)

        has_intrinsics = Base.libllvm_version < v"23"
        @test Miscs._LLVM_HAS_BMI2_INTRINSICS == has_intrinsics

        # The second argument states whether LLVM has the intrinsics, so both outcomes are
        # exercised on every Julia version.
        for U in (UInt32, UInt64)
            bp = grp(U)
            @test Miscs._without_bmi2_backend(bp, Val(true)) === bp

            replaced = Miscs._without_bmi2_backend(bp, Val(false))
            @test replaced isa BitPermutation{U,BenesNetwork{U}}
            @test bitpermute(U(0b1011), replaced) == bitpermute(U(0b1011), benes(U))

            default = Miscs._without_bmi2_backend(bp)
            @test default.backend isa (has_intrinsics ? GRPNetwork : BenesNetwork)
        end

        # Other backends and types are returned untouched.
        for bp in (benes(UInt64), grp(UInt16), grp(UInt128)), has in (true, false)
            @test Miscs._without_bmi2_backend(bp, Val(has)) === bp
        end

        # Whichever backend `perm_wrapper` settles on can be applied.
        for U in (UInt16, UInt32, UInt64, UInt128)
            @test bitpermute(U(0b1011), perm_wrapper(perm, 2, U)) == U(0b1110)
        end
    end

    @testset "_invperm" begin
        using BitPermutations: BitPermutation

        perm1 = [3, 1, 2]
        bp1 = perm_wrapper(perm1, 2, UInt64)
        inv1 = Miscs._invperm(bp1)
        @test inv1 == [2, 3, 1]
        @test inv1 == Base.invperm(Vector(bp1))
        @test Vector(bp1)[inv1] == collect(1:length(perm1))

        perm2 = [2, 5, 1, 4, 3]
        bp2 = perm_wrapper(perm2, 2, UInt64)
        inv2 = Miscs._invperm(bp2)
        @test inv2 == [3, 1, 5, 4, 2]
        @test inv2 == Base.invperm(Vector(bp2))
        @test Vector(bp2)[inv2] == collect(1:length(perm2))
    end

    @testset "rtoldefault" begin
        # Test AbstractFloat types
        @test rtoldefault(Float64) == sqrt(eps(Float64))
        @test rtoldefault(Float32) == sqrt(eps(Float32))
        @test rtoldefault(typeof(1.0)) == sqrt(eps(Float64))
        @test rtoldefault(typeof(1.0f0)) == sqrt(eps(Float32))

        # Test non-AbstractFloat Real types
        @test rtoldefault(Int) == 0
        @test rtoldefault(Int32) == 0
        @test rtoldefault(Rational) == 0
        @test rtoldefault(Rational{Int}) == 0
        @test rtoldefault(typeof(1 // 2)) == 0

        # Test three-argument version with atol=0.0
        @test rtoldefault(Float64, Float64, 0.0) == sqrt(eps(Float64))
        @test rtoldefault(Float32, Float32, 0.0) == sqrt(eps(Float32))
        @test rtoldefault(Int, Int, 0.0) == 0
        @test rtoldefault(Rational, Rational, 0.0) == 0

        # Test three-argument version with atol > 0.0
        @test rtoldefault(Float64, Float64, 1e-10) == 0.0
        @test rtoldefault(Float32, Float32, 1e-10) == 0.0
        @test rtoldefault(Int, Int, 1e-10) == 0.0

        # Test mixed types with atol=0.0
        @test rtoldefault(Float64, Int, 0.0) == sqrt(eps(Float64))
        @test rtoldefault(Int, Float64, 0.0) == sqrt(eps(Float64))
        @test rtoldefault(Float32, Rational, 0.0) == sqrt(eps(Float32))
        @test rtoldefault(Rational, Float32, 0.0) == sqrt(eps(Float32))

        # Test mixed types with atol > 0.0
        @test rtoldefault(Float64, Int, 1e-10) == 0.0
        @test rtoldefault(Int, Float64, 1e-10) == 0.0
        @test rtoldefault(Float32, Rational, 0.5) == 0.0

        # Test with actual values instead of types
        @test rtoldefault(1.0, 2.0, 0.0) == sqrt(eps(Float64))
        @test rtoldefault(1, 2, 0.0) == 0
        @test rtoldefault(1.0, 2, 0.0) == sqrt(eps(Float64))
        @test rtoldefault(1, 2.0, 0.0) == sqrt(eps(Float64))
        @test rtoldefault(1.0, 2.0, 1e-8) == 0.0
    end
end
