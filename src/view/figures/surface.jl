# Definition of the surface plot


using DemoWebsite: get_t
using BoundaryIntegralPDE: data


# temporary fix
const PLOT_DIV = "surface-plot"


function prepare_plot_data(state::SimulationState)
    sol = state._sol[]
    x, y = unique.(eachrow(sol.x))
    z = reshape(sol.u, length(x), length(y))
    return x, y, z
end

# this belongs in application?
function update_plot_z(session, state::SimulationState, plot_div_id=PLOT_DIV)

    _, _, z = prepare_plot_data(state)

    Bonito.evaljs(session, js"""

        plot_div = document.getElementById($plot_div_id);

        za = Array.from({ length: $z.size[0] }, (_, i) =>
            Array.from(
                { length: $z.size[1] },
                (_, j) => $z.array[i * $z.size[0] + j]
            )
        );

        // Keep only the newest pending update.
        plot_div._pendingZ = za;

        // Schedule at most one update at a time.
        if (!plot_div._zUpdateScheduled) {
            plot_div._zUpdateScheduled = true;

            const applyUpdate = async () => {

                const nextZ = plot_div._pendingZ;
                plot_div._pendingZ = null;

                if (nextZ !== null) {
                    const scene = plot_div._fullLayout.scene._scene;
                    scene.saveLayout(plot_div.layout);

                    try {
                        await Plotly.restyle(
                            plot_div,
                            {z: [nextZ]}
                        );
                    } catch (err) {
                        console.error(err);
                    }
                }

                if (plot_div._pendingZ !== null) {
                    requestAnimationFrame(applyUpdate);
                } else {
                    plot_div._zUpdateScheduled = false;
                }
            };

            requestAnimationFrame(applyUpdate);
        }
    """
    )
end

function surface_plot(state::SimulationState; figsize=(200, 400))
    x, y, z = prepare_plot_data(state)

    p = PlotlyLight.plot.surface(x=x, y=y, z=z)

    @info "done plotting"

    return PlotlyLight.html_div(p, PLOT_DIV)
end

