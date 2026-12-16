using YAML
using Configurations

@option struct ApplicationSettings
    host::String
    port::Int
    base_url::String
end

@option struct Settings
    application::ApplicationSettings
end


function make_configuration()
    try
        confdir = joinpath(pwd(), "configuration", "base.yaml")
        y = YAML.load_file(confdir; dicttype = Dict{String,Any})
        c = from_dict(Settings, y)
        return c

    catch e
        c = Settings(ApplicationSettings("0.0.0.0", 8080, "."))
        @error "failed to find configuration file: $e. Fallback to default: $c"
        return c
    end

end
