# Definition of the surface plot


using DemoWebsite: get_t
using BoundaryIntegralPDE: data, polygon

using DelaunayTriangulation
using DelaunayTriangulation: each_solid_triangle


# temporary fix
const PLOT_DIV = "solution-plot"


function prepare_plot_data(
    state::SimulationState;
    mode = :structured,
    skip_delaunay = false,
)
    sol = state._sol[]
    if mode == :structured
        x, y = unique.(eachrow(sol.x))
        z = reshape(sol.u, length(x), length(y)) #reshaping but ws sends vector
        return (; x = x, y = y, z = z)

    elseif mode == :scatter
        x, y = eachrow(sol.x)
        z = sol.u

        x_bdry, y_bdry = eachrow(sol.prob.boundary.x)
        z_bdry = sol.prob.bc|>data

        return (; x = [x; x_bdry], y = [y; y_bdry], z = [z; z_bdry]) #inner points and boundary points

    elseif mode == :tri

        @showtime z = [
            sol.u
            data(sol.prob.bc)
        ]

        kwargs = (;
            type = "mesh3d",
            z = z,
            intensity = z,
            intensitymode = "vertex",
            colorscale = "Plasma",
            cauto = false,
            contour = (show = true, width = 10),
            vertexcolor = z,
            showscale = false, # TODO: don't redo this
        )

        if skip_delaunay
            return kwargs
        end
        # TODO: perform triangulation only on valid points

        @showtime inner_p = [Tuple(p) for p in eachcol(sol.x)]
        @showtime bdary_p = polygon(sol.prob.boundary) # WARN: private api access
        @showtime boundary_nodes, points =
            convert_boundary_points_to_indices([bdary_p]; existing_points = inner_p)
        @showtime tri = triangulate(inner_p; boundary_nodes = boundary_nodes)
        @showtime x, y = (getindex.(tri.points, _idx) for _idx = 1:2)
        @showtime i, j, k = (getindex.(each_solid_triangle(tri), _idx) .- 1 for _idx = 1:3)

        return (; kwargs..., x = x, y = y, i = i, j = j, k = k)


    else
        error("not recognized: $mode")
    end
end

const MODE = :tri

# this belongs in application?
function update_plot_data(
    session,
    state::SimulationState,
    plot_div_id = PLOT_DIV;
    skip_delaunay = false,
)

    d = prepare_plot_data(state; mode = MODE, skip_delaunay = skip_delaunay)

    # @info "inside update"
    # @info [@show (n, m[1:3], m[end-3:end]) for (n, m) in pairs(d)]


    Bonito.evaljs(
        session,
        js"""

        plot_div = document.getElementById($plot_div_id);

        data = $d;
        console.log("data")
        console.log(data)

        if ($MODE === "structured") {
        data.z = Array.from({ length: data.z.size[0] }, (_, i) => // need to reshape after ws deserialization
            Array.from(
                { length: data.z.size[1] },
                (_, j) => data.z.array[i * data.z.size[0] + j]
            )
        );
} else {}
        // Keep only the newest pending update.

        plot_div._pendingData = data;

        // Schedule at most one update at a time.
        if (!plot_div._dataUpdateScheduled) {
            plot_div._dataUpdateScheduled = true;

            const applyUpdate = async () => {

                const nextData = plot_div._pendingData;
                plot_div._pendingData = null;

                if (nextData !== null) {

try{
// for 3d plots: save current wgl camera to allow dragging during update
if(plot_div._fullLayout.scene){
const scene = plot_div._fullLayout.scene._scene;
scene.saveLayout(plot_div.layout);
}
} catch(err) {console.error(err);};

                    console.log("nextData")
                    console.log(nextData)

                    try {
                        await Plotly.restyle(
                            plot_div,
//                            nextData,
//0,
{
        x: [nextData.x],
        y: [nextData.y],
        z: [nextData.z],
        i: [nextData.i],
        j: [nextData.j],
        k: [nextData.k],
        intensity: [nextData.z],
},
                        );
                    } catch (err) {
                        console.error(err);
                    }
                }

                if (plot_div._pendingData !== null) {
                    requestAnimationFrame(applyUpdate);
                } else {
                    plot_div._dataUpdateScheduled = false;
                }
            };

            requestAnimationFrame(applyUpdate);
        }
    """,
    )
end

function surface_plot(state::SimulationState; figsize = (200, 400))
    # d = prepare_plot_data(state, mode=:structured)
    # p = PlotlyLight.plot(;type="surface", d..., connectgaps=false,)

    # x, y, z = prepare_plot_data(state, mode=:scatter)
    # p = PlotlyLight.plot(type="scatter3d", x=x, y=y, z=z, surfaceaxis="2", mode="markers",
    #     surfacecolor="rgba(148, 103, 189, 0.45)", layout=(;autosize=true), marker=(;size=2, color=z))

    d = prepare_plot_data(state, mode = :tri)
    # @info "inside plot"
    # @info [@show (n, m[1:3], m[end-3:end]) for (n, m) in pairs(d)]
    p = PlotlyLight.plot(; d...)

    # p.layout.scene.zaxis.autorangeoptions.clipmax=1.0
    p.layout.scene.zaxis.autorange=false
    p.layout.scene.zaxis.range=[-0.5, 0.5]
    p.layout.scene.aspectmode="cube"
    p.layout.scene.zaxis.showgird=true
    p.layout.scene.zaxis.zeroline=true
    p.layout.scene.bgcolor="transparent"

    #     p.layout.autosize=true
    p.layout.margin=(; l = 4, r = 4, t = 4, b = 4)
    # p.layout.paper_bgcolor="transparent"
    # p.layout.plot_bgcolor="transparent"
    # p.layout.width="100%"
    # p.layout.height="100%"
    #     p.config.responsive=true

    # PlotlyLight.settings.layout.margin.autosize=true
    # PlotlyLight.settings.layout.width="100%"
    # PlotlyLight.settings.layout.height="100%"
    # PlotlyLight.settings.layout.margin.t=0
    # PlotlyLight.settings.layout.margin.l=0
    # PlotlyLight.settings.layout.margin.b=0

    @info "done plotting"

    return PlotlyLight.html_div(p, PLOT_DIV)
end
