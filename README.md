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

$$
\begin{aligned}
\Delta u(x,y) &= 0, && (x,y)\in\Omega,\\
u(x,y) &= g(x,y), && (x,y)\in\partial\Omega,
\end{aligned}
$$

where $\Omega\subset\mathbb{R}^2$ is the domain enclosed by the selected boundary and $g$ is the prescribed Dirichlet boundary data.

The boundary is represented by a discretized closed curve. The numerical problem is constructed and solved through [BoundaryIntegralPDE.jl](https://github.com/sai-kalai/BoundaryIntegralPDE.jl), using the indirect boundary-integral formulation configured in the application.

### Available dashboard inputs

| Input | Current options |
|---|---|
| Boundary geometry | Starfish, circumference  |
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
julia --project=. -e 'using DemoWebsite; DemoWebsite.julia_main()'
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
├── configuration/
│   └── base.yaml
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
- **ViewModel** (`src/viewmodel/`) — defines the interactive controls: state and validation.
- **View** (`src/view/`) — builds the Bonito dashboard, control widgets, and Plotly visualization.

The application and startup layers connect these components:

- `application.jl` creates per-session state.
- `compute.jl` synchronizes control values with the numerical model and triggers a solve.
- `startup.jl` configures the web app, loads the stylesheets, and starts the Bonito server.


```mermaid

flowchart LR
    U["User"] <--> UI["Browser Dashboard<br/>Bonito + HTML/CSS"]
    UI <--> VM["ControlState<br/>Interactive controls"]
    VM --> APP["Application<br/>Session state + callbacks"]
    APP --> MODEL["Model<br/>SimulationState"]
    MODEL --> SOLVER["BoundaryIntegralPDE.jl"]
    SOLVER --> MODEL
    MODEL --> PLOT["PlotlyLight.jl<br/>3D solution visualization"]
    PLOT --> UI

    subgraph View
        UI
        PLOT
    end

    subgraph Application
        APP
    end

    subgraph Model
        MODEL
        SOLVER
    end

    subgraph ViewModel
        VM
    end

```

### Network Communication

The lifecycle of a typical browser session, from the initial page load to
subsequent user interactions is presented in the sequence diagram below. When a
session starts, the application initializes the interactive controls,
constructs the boundary-value problem, and computes the initial solution. The
dashboard then renders the solution as a 3D Plotly surface. When a user changes
a control, the update is propagated to the Julia backend through Bonito's
observable mechanism. The application synchronizes the updated parameters with
the numerical model, runs the solver again, and sends the updated plot data to
the browser. Plotly then refreshes the visualization to reflect the new
solution. Depending on which parameter changed, the application may also need
to recompute the triangulation used for the surface.

```mermaid

sequenceDiagram
    autonumber
    actor User
    participant Browser
    participant Plot as Plotly Visualization
    participant Bonito as Bonito Server
    participant App as Application
    participant VM as ViewModel
    participant Model as Simulation Model
    participant Solver as BoundaryIntegralPDE

    User->>Browser: Open dashboard
    Browser->>Bonito: HTTP request / Open WebSocket connection
    Bonito->>App: Create browser session
    App->>VM: Create ControlState
    VM-->>App: Default controls
    App->>Model: Construct initial problem and algorithm
    Model->>Solver: Solve boundary-value problem
    Solver-->>Model: Initial solution
    Model-->>App: SimulationState
    App-->>Bonito: Build dashboard
    Bonito-->>Browser: HTML, CSS and interactive controls
    Browser->>Plot: Render initial 3D solution

    User->>Browser: Change geometry or boundary data
    Browser->>Bonito: Send observable update: WebSocket message
    Bonito->>App: Trigger synchronization callback
    App->>VM: Read current control values
    VM-->>App: Updated parameters
    App->>Model: Construct updated problem and algorithm
    Model->>Solver: Solve updated problem
    Solver-->>Model: Updated solution
    Model-->>App: Update SimulationState
    App->>Plot: Prepare updated plot data
    Plot->>Browser: Plotly.restyle()
    Browser-->>User: Display updated 3D surface
```


## Configuration and deployment

The server configuration is read from `configuration/base.yaml`. The repository
also contains a Dockerfile intended to build a compiled application. The
container is built locally and then deployed in NorthFlank. The local
build is chosen due to Julia's memory-intensive compilation.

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

MIT

---

For questions, bug reports, or suggestions, please use the [GitHub repository](https://github.com/sai-kalai/bie-demo).
