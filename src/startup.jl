
@showtime using PlotlyLight
function make_app(view_factory=(s)->Dashboard(s.controls, s.simulation))
    tailwind_setup = js"""
    // Configure Tailwind before loading its runtime.
    window.tailwind = {
        config: {
            darkMode: "class",
            theme: {
                extend: {
                    fontFamily: {
                        sans: ["Inter", "system-ui", "sans-serif"],
                        mono: ["JetBrains Mono", "monospace"],
                    },
                    colors: {
                        void: "#050508",
                        obsidian: "#0a0a0f",
                        panel: "#0e0e16",
                        neonPurple: "#b026ff",
                        neonGreen: "#00ff66",
                        neonOrange: "#ff6b00",
                    }
                }
            }
        }
    };

    const script = document.createElement("script");
    script.src = "https://cdn.tailwindcss.com";
    document.head.appendChild(script);
"""

    # Load the external stylesheet as a Bonito asset.
    stylesheet = Bonito.Asset(
        joinpath(pwd(), "assets", "styles.css")
    )
    stylesheet2 = Bonito.Asset(
        joinpath(pwd(), "assets", "styles2.css")
    )

    println(pwd())
    println(stylesheet)

    PlotlyLight.preset.template.plotly_dark!()

    return App(; title="PDE Visualization") do session, request


        @show Base.gc_live_bytes() / 1024^2
        @showtime state = ApplicationState()
        @show Base.gc_live_bytes() / 1024^2
        GC.gc()
        @show Base.gc_live_bytes() / 1024^2

        @show Base.summarysize(state)

        @showtime set_state!(session, state)

        ctr = state.controls

        timestamp = time_ns()

        # hotreload on any user input
        onany((ctr |> observables)...) do args...
            @info "syncing states"

            delta = (time_ns() - timestamp) ÷ 10^6

            if delta > 16 # 16 ms approx 60 fps
                # i += 1
                # acc += delta
                @showtime sync!(state.simulation, state.controls)
                # @warn delta

                @info "time since last sync (ms): $delta"
                @showtime update_plot_z(session, state.simulation)

                timestamp = time_ns()
            end
        end

        # @info os
        # TODO: compute initial state in this callback so that it's unique to the session
        r = DOM.div(
            tailwind_setup,
            stylesheet,
            stylesheet2,
            DOM.div(view_factory(state); class="dashboard-root"),
        )
        # @info session.parent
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
        proxy_url=config.application.base_url,
    )

    catch e
    @error "failed to start server from configuration file: $e"
    Server(
        app,
        "0.0.0.0",
        8080;
        proxy_url=".",
    )
    end
end

@info "started server"

    @info server

    return server
end
