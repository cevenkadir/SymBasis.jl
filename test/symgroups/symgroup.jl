using Test
using SymBasis
using SymBasis.Miscs: perm_k

@testset "Testing SymGroup..." begin
    @testset "Construction of SymGroup" begin
        dofo = DoFObject(:Pet, (:🐶, :🐱, :🐢, :🦜))
        N = 4
        perm = mod1.((1:N) .+ 1, N)
        cycle = [(; perm=perm_k(perm, i)) for i in 0:(N-1)]
        factors = [1.0 for _ in 1:length(cycle)]

        sg1 = SymGroup(dofo, cycle, check_perm, apply_perm, phase_unity, factors, N)
        @test sg1.dofo == dofo
        @test sg1.cycles == cycle
        @test sg1.check == check_perm
        @test sg1.apply == apply_perm
        @test sg1.phase == phase_unity
        @test sg1.factors == factors
        @test sg1.N == N

        @test_throws ArgumentError SymGroup(
            dofo, cycle, check_perm, apply_perm, phase_unity, factors[1:(end-1)], N
        )

        # Backcompatible constructor without explicit phase argument.
        sg1_backcompat = SymGroup(dofo, cycle, check_perm, apply_perm, factors, N)
        @test sg1_backcompat.dofo == dofo
        @test sg1_backcompat.cycles == cycle
        @test sg1_backcompat.check == check_perm
        @test sg1_backcompat.apply == apply_perm
        @test sg1_backcompat.phase(nothing, nothing) == 1
        @test sg1_backcompat.factors == factors
        @test sg1_backcompat.N == N
    end

    @testset "Construction of CombSymGroup" begin

        dofo = dof_object(Spin(1 // 2))
        N = 3
        perm = mod1.((1:N) .+ 1, N)
        cycle = [
            [
                (; N0=N0, N1=length(perm) - N0, N=N),
                (; perm=perm_k(perm, i))]
            for i in 0:(N-1), N0 in 1:(N-1)
        ]
        checks = [check_perm, check_Ns]
        applies = [apply_perm, apply_Ns]
        phases = [phase_unity, phase_unity]
        factors = [1.0 for i in 0:(N-1), N0 in 1:(N-1)]

        csg1 = CombSymGroup(dofo, cycle, checks, applies, phases, factors, N)
        @test csg1.dofo == dofo
        @test csg1.cycles == map(c -> (c...,), cycle)
        @test csg1.check == (checks...,)
        @test csg1.apply == (applies...,)
        @test csg1.phase == (phases...,)
        @test csg1.factors == factors
        @test csg1.N == N

        @test_throws ArgumentError CombSymGroup(
            dofo, cycle, checks, applies, phases, factors[1:(end-1), :], N
        )
        @test_throws ArgumentError CombSymGroup(
            dofo, cycle, checks, applies, phases, factors[:, 1:(end-1)], N
        )
        @test_throws ArgumentError CombSymGroup(
            dofo, cycle, checks[1:(end-1)], applies, phases, factors, N
        )
        @test_throws ArgumentError CombSymGroup(
            dofo, cycle, checks, applies[1:(end-1)], phases, factors, N
        )
        @test_throws ArgumentError CombSymGroup(
            dofo, cycle, checks, applies, phases[1:(end-1)], factors, N
        )

        # Backcompatible constructor without explicit phase argument.
        csg1_backcompat = CombSymGroup(dofo, cycle, checks, applies, factors, N)
        @test csg1_backcompat.dofo == dofo
        @test csg1_backcompat.cycles == map(c -> (c...,), cycle)
        @test csg1_backcompat.check == (checks...,)
        @test csg1_backcompat.apply == (applies...,)
        @test length(csg1_backcompat.phase) == length(applies)
        @test all(f -> f(nothing, nothing) == 1, csg1_backcompat.phase)
        @test csg1_backcompat.factors == factors
        @test csg1_backcompat.N == N
    end

    @testset "∘ for SymGroup" begin
        dofo = dof_object(Spin(3 // 2))
        N = 3
        sg1 = sym(TotalMagnetization(1 // 2, N), dofo)
        sg2 = sym(Translational(1, mod1.((1:N) .+ 1, N)), dofo)
        sg3 = sym(SpatialReflection(-1, mod1.(N:-1:1, N)), dofo)
        csg = sg1 ∘ sg2

        @testset "SymGroup ∘ SymGroup" begin
            @test csg.dofo == dofo
            @test csg.check == (sg1.check, sg2.check)
            @test csg.apply == (sg1.apply, sg2.apply)
            @test csg.phase == (sg1.phase, sg2.phase)
            for i in eachindex(sg1.cycles), j in eachindex(sg2.cycles)
                @test csg.cycles[i, j] == (sg1.cycles[i], sg2.cycles[j])
                @test csg.factors[i, j] ≈ sg1.factors[i] * sg2.factors[j]
            end

            @test_throws ArgumentError begin
                sg1 ∘ sym(TotalMagnetization(1 // 2, N + 1), dof_object(Spin(3 // 2)))
            end
        end

        @testset "CombSymGroup ∘ SymGroup" begin
            csg2 = csg ∘ sg3
            @test csg2.dofo == dofo
            @test csg2.check == (csg.check..., sg3.check)
            @test csg2.apply == (csg.apply..., sg3.apply)
            @test csg2.phase == (csg.phase..., sg3.phase)
            for i in eachindex(sg1.cycles),
                j in eachindex(sg2.cycles),
                k in eachindex(sg3.cycles)

                @test csg2.cycles[i, j, k] == (csg.cycles[i, j]..., sg3.cycles[k])
                @test csg2.factors[i, j, k] ≈ csg.factors[i, j] * sg3.factors[k]
            end

            @test_throws ArgumentError begin
                csg ∘ sym(
                    SpatialReflection(-1, mod1.((N-1):-1:1, N)), dof_object(Spin(3 // 2))
                )
            end
        end

        @testset "SymGroup ∘ CombSymGroup" begin
            csg3 = sg3 ∘ csg
            @test csg3.dofo == dofo
            @test csg3.check == (sg3.check, csg.check...)
            @test csg3.apply == (sg3.apply, csg.apply...)
            @test csg3.phase == (sg3.phase, csg.phase...)
            for i in eachindex(sg3.cycles),
                j in eachindex(sg1.cycles),
                k in eachindex(sg2.cycles)

                @test csg3.cycles[i, j, k] == (sg3.cycles[i], csg.cycles[j, k]...)
                @test csg3.factors[i, j, k] ≈ sg3.factors[i] * csg.factors[j, k]
            end

            @test_throws ArgumentError begin
                sym(
                    SpatialReflection(-1, mod1.((N-1):-1:1, N)), dof_object(Spin(3 // 2))
                ) ∘ csg
            end
        end

        @testset "CombSymGroup ∘ CombSymGroup" begin
            csg4 = csg ∘ csg
            @test csg4.dofo == dofo
            @test csg4.check == (csg.check..., csg.check...)
            @test csg4.apply == (csg.apply..., csg.apply...)
            @test csg4.phase == (csg.phase..., csg.phase...)
            for i in eachindex(sg1.cycles),
                j in eachindex(sg2.cycles),
                k in eachindex(sg1.cycles),
                l in eachindex(sg2.cycles)

                @test csg4.cycles[i, j, k, l] == (csg.cycles[i, j]..., csg.cycles[k, l]...)
                @test csg4.factors[i, j, k, l] ≈ csg.factors[i, j] * csg.factors[k, l]
            end
        end
    end

    @testset "Base.summary for SymGroup" begin
        dofo = dof_object(Spin(1 // 2))
        N = 3
        sg = sym(TotalMagnetization(1 // 2, N), dofo)

        summ = summary(sg)
        @test contains(summ, "SymGroup")
        @test contains(summ, "cycle(s)")
        @test contains(summ, string(length(sg.cycles)))
    end

    @testset "Base.summary for CombSymGroup" begin
        dofo = dof_object(Spin(1 // 2))
        N = 3
        sg1 = sym(TotalMagnetization(1 // 2, N), dofo)
        sg2 = sym(Translational(1, mod1.((1:N) .+ 1, N)), dofo)
        csg = sg1 ∘ sg2

        summ = summary(csg)
        @test contains(summ, "CombSymGroup")
        @test contains(summ, "size of cycles")
        @test contains(summ, string(size(csg.cycles)))
    end

    @testset "Base.show for SymGroup" begin
        dofo = dof_object(Spin(1 // 2))
        N = 3
        sg = sym(TotalMagnetization(1 // 2, N), dofo)

        # Test compact show
        io_compact = IOContext(IOBuffer(), :compact => true)
        show(io_compact, sg)
        str_compact = String(take!(io_compact.io))
        @test contains(str_compact, "SymGroup")
        @test contains(str_compact, "cycle(s)")

        # Test non-compact show
        io = IOBuffer()
        show(io, sg)
        str = String(take!(io))
        @test contains(str, "SymGroup")
        @test contains(str, "N:")
        @test contains(str, "DoF-object:")
        @test contains(str, "cycles:")
        @test contains(str, "factors:")
        @test contains(str, "check:")
        @test contains(str, "apply:")
        @test contains(str, "phase:")

        # Test text/plain MIME
        io_mime = IOBuffer()
        show(io_mime, MIME("text/plain"), sg)
        str_mime = String(take!(io_mime))
        @test contains(str_mime, "SymGroup")
        @test contains(str_mime, "N:")

        # Test edge case: SymGroup with zero cycles
        sg_empty = SymGroup(
            dofo,
            NamedTuple[],
            check_perm,
            apply_perm,
            phase_unity,
            Float64[],
            N,
        )
        io_empty = IOBuffer()
        show(io_empty, sg_empty)
        str_empty = String(take!(io_empty))
        @test contains(str_empty, "SymGroup")
        @test contains(str_empty, "∅")
    end

    @testset "Base.show for CombSymGroup" begin
        dofo = dof_object(Spin(1 // 2))
        N = 3
        sg1 = sym(TotalMagnetization(1 // 2, N), dofo)
        sg2 = sym(Translational(1, mod1.((1:N) .+ 1, N)), dofo)
        csg = sg1 ∘ sg2

        # Test compact show
        io_compact = IOContext(IOBuffer(), :compact => true)
        show(io_compact, csg)
        str_compact = String(take!(io_compact.io))
        @test contains(str_compact, "CombSymGroup")
        @test contains(str_compact, "size of cycles")

        # Test non-compact show
        io = IOBuffer()
        show(io, csg)
        str = String(take!(io))
        @test contains(str, "CombSymGroup")
        @test contains(str, "N:")
        @test contains(str, "DoF-object:")
        @test contains(str, "cycles:")
        @test contains(str, "factors:")
        @test contains(str, "check:")
        @test contains(str, "apply:")
        @test contains(str, "phase:")
        @test contains(str, "preview")

        # Test text/plain MIME
        io_mime = IOBuffer()
        show(io_mime, MIME("text/plain"), csg)
        str_mime = String(take!(io_mime))
        @test contains(str_mime, "CombSymGroup")
        @test contains(str_mime, "N:")
        @test contains(str_mime, "preview")
    end
    @testset "factor type" begin
        using SymBasis: factortype

        N = 4
        shift = mod1.((1:N) .+ 1, N)
        spin = dof_object(Spin(1 // 2))
        fermion = dof_object(SpinlessFermion())
        sz = sym(TotalMagnetization(0, N), spin)
        tr = sym(Translational(1, shift), spin)
        pr = sym(SpatialReflection(-1, reverse(1:N)), spin)
        pr_f = sym(SpatialReflection(-1, reverse(1:N)), fermion)

        cycles = [(; N0=2, N1=2, N=4)]
        float_phase(_, _) = 1.0f0
        sg_float = SymGroup(spin, cycles, check_Ns, apply_Ns, float_phase, [1], 4)

        state = bi"0110"2
        for sg in (sz, tr, pr, pr_f, sg_float, sz ∘ sz, sz ∘ pr, sz ∘ tr ∘ pr)
            @test isconcretetype(factortype(sg))
            @test @inferred(representative(state, sg))[2] isa factortype(sg)
        end
        @test @inferred(sz ∘ tr) isa CombSymGroup

        unstable_phase(_, state) = isodd(state.value) ? 1 : 1im
        sg_unstable = SymGroup(spin, cycles, check_Ns, apply_Ns, unstable_phase, [1], 4)
        sg_fixed = SymGroup{2,Rational{Int},UInt,Complex{Int}}(
            spin, cycles, check_Ns, apply_Ns, unstable_phase, [1], 4
        )
        @test !isconcretetype(factortype(sg_unstable))
        @test @inferred(representative(bi"0011"2, sg_fixed))[2] === 1 + 0im
        @test basis(spin, 4, sg_unstable).norms ≈ basis(spin, 4, sg_fixed).norms
    end
end
