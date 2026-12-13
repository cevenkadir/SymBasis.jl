module SymGroups

include("symgroup.jl")
export SymGroup, CombSymGroup
export factortype

include("predefined_funcs/general.jl")
export AbstractSymSpec
export Translational, SpatialReflection, Rotational
export check_Ns, check_Nₛ, check_perm, check_flip
export apply_Ns, apply_Nₛ, apply_perm, apply_flip
export WeightedCounts
export phase_unity
export sym

include("predefined_funcs/spin.jl")
export TotalMagnetization, SpinMultipole, SpinInversion
export check_multipole
export apply_multipole

include("predefined_funcs/boson.jl")
export ParticleNumberConservation, TotalBosonicNumber

include("predefined_funcs/fermion.jl")
export TotalSpinlessFermionicNumber
export TotalSpinfulFermionicNumber, FermionicSpinInversion
export phase_perm_fermionic

end
