using YAML
using Configurations

@option struct ApplicationSettings
    host::String
    port::UInt16
    base_url::String
end

@option struct Settings
    application::ApplicationSettings
end


function make_configuration()
    confdir = joinpath(pwd(), "configuration", "base.yaml")
    y = YAML.load_file(confdir; dicttype=Dict{String, Any})
    c = from_dict(Settings, y)
    return c

end
