using PlotlyLight

function make_app(view_factory=(s)->Dashboard(s.controls, s.simulation))

    # Load the external stylesheet as a Bonito asset.
    stylesheet = Bonito.Asset(
        joinpath(pwd(), "assets", "styles.css")
    )

    println(pwd())

    PlotlyLight.preset.template.plotly_dark!()

    return App(; title="PDE Visualization") do session, request

        state = ApplicationState()

        set_state!(session, state)

        ctr = state.controls

        timestamp = time_ns()

        # hotreload on any user input
        onany((ctr |> observables)...) do args...
            @info "syncing states"

            delta = (time_ns() - timestamp) ÷ 10^6

            if delta > 16 # 16 ms approx 60 fps
                # i += 1
                # acc += delta
                @time sync!(state.simulation, state.controls)
                # @warn delta

                @info "time since last sync (ms): $delta"
                update_plot_z(session, state.simulation)

                timestamp = time_ns()
            end
        end

        # @info os
        # TODO: compute initial state in this callback so that it's unique to the session
        r = DOM.div(
            stylesheet,
            DOM.div(view_factory(state); class="dashboard-root"),
        )
        # @info session.parent
        return r

    end
end

function start_server(app)
    server = Server(
        app,
        "0.0.0.0",
        8080;
        # proxy_url=".",
    )
    return server
end
