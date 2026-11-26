function DefaultCard(content=DOM.div(); class_name)
    return Card(content; class=class_name)
end

function Controls(controls::ControlState)
    return make_view(controls)
end

function Dashboard(controls::ControlState, simulation::SimulationState)
    # The plot that the frontend displays.


    sidebar = DefaultCard(
        Controls(controls);
        class_name="dashboard-card dashboard-sidebar",
    )

    header = DefaultCard(
        "BoundaryIntegralEquations.jl live demo";
        class_name="dashboard-card dashboard-header",
    )

    main = DefaultCard(
        surface_plot(simulation; figsize=(1300, 760))
        ;
        class_name="dashboard-card dashboard-main",
    )

    footer = DefaultCard(
        DOM.a(
            "GitHub";
            href="https://github.com/sai-kalai/BoundaryIntegralEquations.jl",
        );
        class_name="dashboard-card dashboard-footer",
    )

    return Grid(
        sidebar,
        header,
        main,
        footer;
        columns="2fr 5fr",
        rows="1fr 10fr 1fr",
        areas="""
        'header header'
        'sidebar main'
        'footer footer';
        """,
        width="100%",
        height="100%",
        class="dashboard-grid",
    )
end

