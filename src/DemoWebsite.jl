
module DemoWebsite


# abstract type AbstractControl end

# util, temporary fix
function get_t(n)
    range(0, 2π; length = n + 1)[1:(end-1)]
end

include("configuration.jl")

include("model/Model.jl")
include("viewmodel/ViewModel.jl")
include("view/View.jl")

using .Model
using .ViewModel
using .View

include("compute.jl")
include("application.jl")
include("startup.jl")


# export Model

export start_server, make_app

export main

function real_main()
    @showtime app = make_app()
    @showtime server = start_server(app)
    return server
end


function julia_main()::Cint
    @info "julia main"
    server = real_main()
    wait(server)
    return 0
end

function @main(ARGS)
    @info ARGS
    julia_main()
    return 0
end


include("precompiles.jl")

end
