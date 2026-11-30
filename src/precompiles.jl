
using PrecompileTools
using HTTP


@compile_workload begin

    @info "precompile workload start"
    server = real_main()
    resp = HTTP.get("http://$(server.url):$(server.port)")
    GC.gc()
    @info "precompile workload end"

end
