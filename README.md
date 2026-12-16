# BIE Solver Dashboard

An interactive web-based visualization tool for exploring two-dimensional Laplace boundary-value problems using boundary integral methods.

The application combines a Julia-based numerical backend with a browser-based dashboard. Users can adjust the boundary geometry and boundary data, then inspect the resulting solution as an interactive 3D surface.

> **Project status:** Work in progress. The current implementation is a demonstrator focused on the interior Laplace problem with Dirichlet boundary conditions. APIs, controls, and deployment workflows may change.

## Overview

The dashboard is designed to make boundary-integral PDE experiments easier to explore. Rather than editing parameters and rerunning a script for every variation, users can modify inputs in the browser and see the computed solution update.

The current application includes:

- **Interactive boundary geometry** — choose between a starfish-shaped boundary and a circle, and adjust the geometry parameters.
- **Configurable boundary data** — explore bump, sinusoidal, and wave-packet profiles.
- **Numerical resolution control** — change the number of boundary nodes used to discretize the problem.
- **3D solution visualization** — inspect the computed solution on a triangulated surface using Plotly.
- **Reactive updates** — changes to the controls trigger a new solve and update the visualization.
- **Session-specific state** — each browser session receives its own application state.

## Mathematical problem

The current demo considers the interior Laplace boundary-value problem

\[
\begin{aligned}
\Delta u(x,y) &= 0, && (x,y)\in\Omega,\\
u(x,y) &= g(x,y), && (x,y)\in\partial\Omega,
\end{aligned}
\]

where \(\Omega\subset\mathbb{R}^2\) is the domain enclosed by the selected boundary and \(g\) is the prescribed Dirichlet boundary data.

The boundary is represented by a discretized closed curve. The numerical problem is constructed and solved through [BoundaryIntegralPDE.jl](https://github.com/sai-kalai/BoundaryIntegralPDE.jl), using the indirect boundary-integral formulation configured in the application.

### Available dashboard inputs

| Input | Current options |
|---|---|
| Boundary geometry | Starfish, circumference (circle) |
| Boundary discretization | Number of boundary nodes |
| Boundary data | Bump, sinusoidal, wave packet |
| PDE | Laplace equation |
| Domain side | Interior |
| Boundary condition | Dirichlet |

The boundary-data profiles expose parameters such as amplitude, frequency, phase, spread, and center, depending on the selected profile. The starfish geometry exposes rotation, radius, tip count, and tip size.

## Technology stack

| Component | Technology | Role |
|---|---|---|
| Language | [Julia](https://julialang.org/) | Application and numerical workflow |
| Web application | [Bonito.jl](https://github.com/SimonDanisch/Bonito.jl) | Server-rendered interactive web UI |
| PDE backend | [BoundaryIntegralPDE.jl](https://github.com/sai-kalai/BoundaryIntegralPDE.jl) | Boundary-value problem and solver |
| Plotting | [PlotlyLight.jl](https://github.com/JuliaComputing/PlotlyLight.jl) | Interactive 3D visualization |
| Triangulation | [DelaunayTriangulation.jl](https://github.com/JuliaGeometry/DelaunayTriangulation.jl) | Triangulation of visualization points |
| UI styling | CSS and Tailwind CSS | Dashboard layout and styling |
| Configuration | YAML | Server configuration |

## Getting started

### Requirements

- Julia **1.13** (the version used by the repository's Dockerfile).
- Git.
- A modern web browser.

### Run locally

Clone the repository and switch to the development branch:

```bash
git clone --branch many-changes https://github.com/sai-kalai/bie-demo.git
cd bie-demo
```

Instantiate the Julia project dependencies:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate()'
```

Start the application:

```bash
julia --project=. -e 'using DemoWebsite; server = DemoWebsite.start_server(DemoWebsite.make_app()); wait(server)'
```

By default, the application listens on **http://localhost:8080**.

If you change the server configuration, edit `configuration/base.yaml`:

```yaml
application:
  host: 0.0.0.0
  port: 8080
  base_url: "."
```

- `host` controls the interface the server binds to.
- `port` sets the listening port.
- `base_url` configures the proxy/base URL used by Bonito.

## Using the dashboard

1. Start the server and open the local URL in your browser.
2. Select a boundary geometry.
3. Adjust its geometric parameters and the number of boundary nodes.
4. Choose a boundary-data profile and tune its parameters.
5. Explore the resulting 3D solution surface. The visualization updates when the relevant controls change.

The current implementation recomputes the solution in response to control changes. Increasing the boundary resolution can increase computation time.

## Project structure

```text
bie-demo/
├── assets/
│   ├── styles.css
│   └── styles2.css
├── configuration/
│   └── base.yaml
├── scripts/
│   └── build_sysimage.jl
├── src/
│   ├── DemoWebsite.jl
│   ├── application.jl
│   ├── compute.jl
│   ├── configuration.jl
│   ├── startup.jl
│   ├── model/
│   │   ├── Model.jl
│   │   └── state.jl
│   ├── view/
│   │   ├── View.jl
│   │   ├── html.jl
│   │   ├── layout.jl
│   │   └── figures/
│   └── viewmodel/
│       ├── ViewModel.jl
│       ├── bc.jl
│       ├── boundary.jl
│       └── util.jl
├── test/
├── Project.toml
├── Dockerfile
└── README.md
```

### Architecture

The code is organized into three main layers:

- **Model** (`src/model/`) — represents the boundary-value problem, solver configuration, and simulation state.
- **ViewModel** (`src/viewmodel/`) — defines the interactive controls and the parameterized boundary and boundary-data shapes.
- **View** (`src/view/`) — builds the Bonito dashboard, control widgets, and Plotly visualization.

The application and startup layers connect these components:

- `application.jl` creates per-session state.
- `compute.jl` synchronizes control values with the numerical model and triggers a solve.
- `startup.jl` configures the web app, loads the stylesheets, and starts the Bonito server.

## Configuration and deployment

The server configuration is read from `configuration/base.yaml`. The repository also contains a Dockerfile intended to build a compiled application.

**Container build status:** The Dockerfile in this branch currently refers to `Manifest.toml` and `scripts/simple.jl`, neither of which is present in the branch tree. Consequently, the checked-in Docker build is not yet self-contained. The Docker workflow should be updated and tested before relying on it for deployment.

## Development

The Julia package environment is defined in `Project.toml`. After changing dependencies, instantiate the environment again:

```bash
julia --project=. -e 'using Pkg; Pkg.resolve(); Pkg.instantiate()'
```

Run the test suite with:

```bash
julia --project=. -e 'using Pkg; Pkg.test()'
```

The test files are located in `test/`.

## Current scope and future work

This repository is an evolving demo rather than a general-purpose PDE platform. The current implementation is centered on the interior Laplace equation and Dirichlet data. Potential directions for further development include:

- Additional PDEs and boundary-condition types.
- Exterior-domain problems.
- More boundary geometries and boundary-data profiles.
- Improved numerical diagnostics and comparison against reference solutions.
- A reproducible, tested container build and deployment workflow.

## License

No license file is currently present in this branch. Until a license is added, the repository should not be assumed to grant standard open-source reuse or redistribution rights.

---

For questions, bug reports, or suggestions, please use the [GitHub repository](https://github.com/sai-kalai/bie-demo).
