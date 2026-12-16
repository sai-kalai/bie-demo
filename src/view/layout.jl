function DefaultCard(content = DOM.div(); class)
    return DOM.div(content; class = class)
end

function Controls(session::Bonito.Session, controls::ControlState)
    return make_view(session, controls)
end

function Dashboard(
    session::Bonito.Session,
    controls::ControlState,
    simulation::SimulationState,
)
    # The plot that the frontend displays.
    sidebar =
        DefaultCard(Controls(session, controls); class = "dashboard-card dashboard-sidebar")

    header = DefaultCard(
[DOM.h1(
"BIE",
DOM.span("//";class= "text-neonPurple text-glow-purple"),
"SOLVER DASHBOARD",
DOM.span("V0.1";class="hidden sm:inline-block text-[10px] font-mono uppercase tracking-widest px-1.5 py-0.5 rounded bg-neonPurple/15 text-neonPurple")
),

DOM.p(
" ∇²u = 0 |  Laplace Boundary Value Problem",
class="text-[11px] font-mono text-zinc-400 tracking-tight"

)

];
        class = "dashboard-card dashboard-header",
    )

    main = DefaultCard(
        surface_plot(simulation; figsize = (1300, 760));
        class = "dashboard-card dashboard-main",
    )

    footer = DefaultCard(
        DOM.a("GitHub"; href = "https://github.com/sai-kalai/bie-demo");
        class = "dashboard-card dashboard-footer",
    )

    #NOTE: style here
    return Grid(sidebar, header, main, footer; class = "dashboard-grid")
end
