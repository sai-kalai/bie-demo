# Logic and data storage for Bonito web app
#
@showtime using Bonito

struct ApplicationState{C,S}
    controls::C
    simulation::S
end

# Default state
function ApplicationState()
    @showtime controls = ViewModel.ControlState()

    @showtime prob = ViewModel.make_prob(controls)
    @showtime alg = ViewModel.make_alg(controls)

    @showtime sol = Model.make_sol(prob, alg) # TODO: probably shouldn't be calling model directly

    return ApplicationState(
        controls,
        SimulationState(Observable(prob), Observable(alg), Observable(sol))
    )
end

# Store one state per browser session
const APP_STATE_KEY = :demowebsite_applicationstate

function set_state!(session, state)
    Bonito.set_metadata!(session, APP_STATE_KEY, state)
end
function get_state(session)
    Bonito.get_metadata(session, APP_STATE_KEY) # crash here if no state
end

function list_sessions(server::Server=Bonito.get_server())
    lock(server.websocket_routes.lock) do
        [
            conn.session
            for (_, conn) in server.websocket_routes.table
            if conn isa Bonito.WebSocketConnection &&
                !isnothing(conn.session)
        ]
    end
end



