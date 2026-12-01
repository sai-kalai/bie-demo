module Model

# Definition of the data entities of this website:
# domain geometry and parameters, boundary condition shapes and parameters,
# solver configuration, etc.

@showtime using BoundaryIntegralPDE
@showtime using Observables

include("state.jl")

export SimulationState, make_prob, make_alg, make_sol, simulate!

end # module Model
