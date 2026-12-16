# Definition of how the HTML representation of control elements

using Printf
using Hyperscript


function pde_card(title::AbstractString, contents...)
    return Bonito.DOM.div(
        Bonito.DOM.span("", class = "w-2 h-2 rounded-xs bg-neonPurple"),
        Bonito.DOM.h2(title; class = "pde-card-title"),
        contents...;
        class = "pde-card",
    )
end

function make_view(args...; kwargs...)
    make_view(Bonito.Session(), args...; kwargs...)
end

function make_view(session::Bonito.Session, c::ControlState)

    # TODO: remove coupling to layout distribution
    return Grid(
        pde_card(
            "Boundary Geometry",
            make_view(
                session,
                c.numpoints;
                step = 10,
                text = "Number of Nodes",
                symbol = "N",
            ),
            make_view(session, c.boundaryshape; legend = "Shape"),
        ),
        pde_card("Boundary Conditions",

        make_view(session, c.bcshape, legend = "Function");


),
        pde_card("Visualization",

"3D Surface Plot"


),
        class = "pde-controls",
    )
end

function Observables.ObservablePair(session::Bonito.Session, args...; kwargs...)
    return Observables.ObservablePair(
        args...;
        kwargs...,
        subscribe = (f, o)->on(f, session, o),
    )

end


function label_for(contents...; for_id, kwargs...)
    lab = DOM.label(contents...; kwargs...)
    Hyperscript.attrs(lab)["for"] = for_id
    return lab
end


# TODO: if the max/min properties are updated, that is also observed
function make_view(
    session::Bonito.Session,
    x::RealInRange;
    step = nothing,
    length = nothing,
    format = nothing,
    symbol = "",
    text = "",
)
    if isnothing(format)
        format = string
    end

    slider_id = string(gensym(:slider))# ???

    slider = Bonito.Slider(
        range(x |> minimum, x |> maximum; step = step, length = length),
        id = slider_id,
        class = "neon-slider",
    )

    slider[] = value(x)

    # prevents client side snapping from feeding back
    # TODO: strange: needed to add slider.value, somehow can't observe the slider itself?
    ObservablePair(session, slider.value, observable(x))

    o_value = map(format, slider.value)
    return DOM.div(
        DOM.div(
            label_for(
                DOM.span(symbol; class = "symbol"),
                DOM.span(text; class = "text"),
                ;
                for_id = slider_id,
                class = "info",
            ),
            label_for(DOM.span(o_value; class = "value"); for_id = slider_id),
            ;
            class = "pde-slider-header",
        ),
        slider;
        class = "pde-slider-row",
    )


    # return Bonito.Labeled(slider, map(format, slider.value)) # value is also an observable

end

# TODO: session is needed for on!!

# fallback: try to make a div
function make_view(session::Bonito.Session, args...)
    return DOM.div(args...)
end

# TODO: type is not expressive enough. also dict is a bad idea, use vector and index

function make_view(
    session::Bonito.Session,
    x::Choice;
    type = :radio,
    class = "pde-select-buttons",
    legend = "",
)

    if type == :dropdown
        names = keys(x) |> collect
        @info names #WARN: order might be important

        dropdown = Bonito.Dropdown(
            names;
            index = findfirst(==(chosen(x)), names),
            option_to_string = string,
        )

        ObservablePair(session, dropdown.value, observable(x))


        # The selected variant determines which controls are displayed.
        variant_view = map(session, observable(x)) do _
            make_view(session, value(x))
        end
        return Bonito.DOM.div(dropdown, variant_view;)

    elseif type == :radio
        # brittle

        # problem: this does not preserve order (keys)
        names = collect(keys(x._choices))

        # Browser-facing selection (1-based index)
        idx = Observable(something(findfirst(==(chosen(x)), names), 1))

        # Bidirectional Julia-side synchronization
        pair = ObservablePair(
            session,
            idx,
            observable(x);
            f = i -> names[i],
            g = name -> findfirst(==(name), names),
        )

        # Seems to work :DD

        group_name = string(gensym(:choice))# ???

        variant = DOM.div(map(session, observable(x)) do _
            make_view(session, value(x))
        end; class = "variant")

        # Construct radio inputs
        # TODO: make view from mapping into observable
        root = DOM.fieldset(
            DOM.legend(legend),
DOM.div(
            map(enumerate(names)) do (i, name)
                value = string(i)
                id = "$group_name-$value"

                lab = label_for(string(name); for_id = id)

                DOM.div(
                    DOM.input(type = "radio", id = id, name = group_name, value = value),
                    lab,
                    ;
                    class = "button",
                )
            end...

; class="buttons"),
            variant,
            ;
            class = "pde-select",
        )

        #         root = DOM.div(
        # buttons,
        # # variant
        # ;
        # class = "pde-select"
        # )

        # Browser <-> Julia synchronization
        Bonito.onload(
            session,
            root,
            js"""
    function onload(element) {
        const inputs = element.querySelectorAll('input[type="radio"]');

        function set_selected(index) {
            inputs.forEach(input => {
                input.checked = Number(input.value) === index;
            });
        }

        // Browser -> Julia
        inputs.forEach(input => {
            input.addEventListener("change", event => {
                if (event.target.checked) {
                    ($(idx)).notify(Number(event.target.value));
                }
            });
        });

        // Initial state
        set_selected($(idx[]));

        // Julia -> browser
        ($(idx)).on(set_selected);
    }
""",
        )
        return root
    end


end

floatformat(v) = @sprintf("%.2f", v)
intformat(v) = @sprintf("%d", v)

# NOTE: this seems tedious to define individually, but may be the correct choice
# TODO: find a better abstraction for defining formatting
function make_view(session::Bonito.Session, x::Starfish)
    return Bonito.DOM.div(# θ₀ω
        make_view(
            session,
            x.R;
            length = 100,
            format = floatformat,
            text = "Size",
            symbol = "⌀",
        ), # TODO: this data belongs in the viewmodel
        make_view(
            session,
            x.t0;
            length = 100,
            format = floatformat,
            text = "Rotation",
            symbol = "∢",
        ), # make default be inferred from dtype of RealInRange
        make_view(
            session,
            x.w;
            step = 1,
            format = intformat,
            text = "Number of Tips",
            symbol = "🟒",
        ),
        make_view(
            session,
            x.a;
            length = 100,
            format = floatformat,
            text = "Size of Tips",
            symbol = "𓇼",
        ),
    )
end

function make_view(session::Bonito.Session, x::Circumference)
    return Bonito.DOM.div(
        make_view(
            session,
            x.R;
            length = 100,
            format = floatformat,
            text = "Size",
            symbol = "⌀",
        ), # TODO: this data belongs in the viewmodel
    )
end

function make_view(session::Bonito.Session, x::Bump)
    return Bonito.DOM.div(
        make_view(session, x.A; length = 100, format = floatformat, symbol="A", text = "Amplitude"),
        make_view(session, x.α; length = 100, format = floatformat, symbol="α", text = "Spread"),
        make_view(session, x.μ; length = 100, format = floatformat, symbol="μ", text = "Center"),
    )
end

function make_view(session::Bonito.Session, x::Sinusoidal)
    return Bonito.DOM.div(
# maybe these data should be contained by the realinrange type? viewmodel is still view, it should contain user-facing information
make_view(session, x.A; length = 100, format = floatformat, text  = "Amplitude", symbol="A"),
make_view(session, x.ω; length = 100, format = floatformat, text  = "Frequency", symbol="ω"),
make_view(session, x.ϕ; length = 100, format = floatformat, text  = "Phase", symbol="ϕ"),
    )
end

# TODO: need abc to group sll these "viewable" structs. structs are product type, Choice is sum type

function make_view(session::Bonito.Session, x::WavePacket)
    return Bonito.DOM.div(
        make_view(session, x.A; length = 100, format = floatformat, text = "Amplitude", symbol="A"),
        make_view(session, x.α; length = 100, format = floatformat, text = "Spread", symbol="α"),
        make_view(session, x.μ; length = 100, format = floatformat, text = "Center", symbol="μ"),
        make_view(session, x.ω; length = 100, format = floatformat, text = "Frequency", symbol="ω"),
        make_view(session, x.ϕ; length = 100, format = floatformat, text = "Phase", symbol="ϕ"),
    )
end
