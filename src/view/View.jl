
module View

@showtime begin
    using Observables
    using Observables: ObservablePair
    using Bonito
    using PlotlyLight
end


# TODO: make this an ext package to support different plotting/etc
using ..ViewModel
using ..Model


include("html.jl")
include("layout.jl")
include("figures/bc.jl")
include("figures/boundary.jl")
include("figures/surface.jl")


export make_view, surface_plot, update_plot_data
export Dashboard

end
