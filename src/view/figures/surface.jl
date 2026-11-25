# Definition of the surface plot


using DemoWebsite: get_t
using BoundaryIntegralPDE: data


function surface_plot(state::SimulationState; figsize=(200, 400))

    sol = state._sol[]
    x, y = unique.(eachrow(sol.x))

    z = reshape(sol.u, length(x), length(y))

    p = PlotlyLight.plot.surface(x=x, y=y, z=z)

    @info "done plotting"

    return p
end

