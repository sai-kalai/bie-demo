
@showtime using PlotlyLight
function make_app(
    view_factory = (session, appstate)->begin
        Dashboard(session, appstate.controls, appstate.simulation)
    end,
)

    # Load the external stylesheet as a Bonito asset.
    stylesheets = [Bonito.Asset(joinpath(pwd(), "assets", n))

                   for n in [
        "styles.css",
        "styles2.css",
    ]]

    println(pwd())

    PlotlyLight.preset.template.plotly_dark!()

    return App(; title = "PDE Visualization") do session, request


        @show Base.gc_live_bytes() / 1024^2
        @showtime state = ApplicationState()
        @show Base.gc_live_bytes() / 1024^2
        GC.gc()
        @show Base.gc_live_bytes() / 1024^2

        @show Base.summarysize(state)

        @showtime set_state!(session, state)

        ctr = state.controls

        timestamp = time_ns()

        function sync_cb(skip_delaunay::Bool)
            @info "syncing states"
            @show skip_delaunay

            delta = (time_ns() - timestamp) ÷ 10^6

            if delta > 16 # 16 ms approx 60 fps
                # i += 1
                # acc += delta
                @showtime sync!(state.simulation, state.controls)
                # @warn delta

                @info "time since last sync (ms): $delta"
                @showtime update_plot_data(
                    session,
                    state.simulation;
                    skip_delaunay = skip_delaunay,
                )
                timestamp = time_ns()
            end
        end

        # hotreload on any user input
        onany((ctr.bcshape |> observables)...) do args...
            sync_cb(true)
        end

        # WARN: high coupling, this will break
        onany(
            (ctr.numpoints |> observables)...,
            (ctr.boundaryshape |> observables)...,
        ) do args...
            sync_cb(false)
        end

        # @info os
        # TODO: compute initial state in this callback so that it's unique to the session
        r = DOM.html(
            DOM.head(
                DOM.meta(charset = "UTF-8"), # huh?
                # DOM.title(
                #     "PDE // SOLVER STUDIO — Interactive Spectral & Finite-Difference Engine",
                # ),
                Bonito.TailwindCSS,
                stylesheets...,
            ),
            DOM.body(DOM.div(view_factory(session, state); class = "dashboard-root")),
        )
        return r

    end
end

function start_server(app)

    server = begin
        try
            config = make_configuration()
            @info config
            Server(
                app,
                config.application.host,
                config.application.port;
                proxy_url = config.application.base_url,
            )

        catch e
            @error "failed to start server from configuration file: $e"
            Server(app, "0.0.0.0", 8080; proxy_url = ".")
        end
    end

    @info "started server"

    @info server

    return server
end
