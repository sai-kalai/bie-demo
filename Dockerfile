# ==========================================
# Stage 1: Build the application
# ==========================================
FROM julia:1.13 AS builder

WORKDIR app

# PackageCompiler needs a C/C++ toolchain. GNU time is used for build
# diagnostics. Neither is installed in the runtime stage.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    time \
    && rm -rf /var/lib/apt/lists/*


# install juliac app
RUN /usr/bin/time -v julia \
    --startup-file=no \
    -e 'using Pkg; Pkg.Apps.add("JuliaC")'



# Copy application sources only after dependency installation to retain
# the dependency layers in the Docker cache when application code changes.
# NOTE: this is actually not true. the intended behavior of juliac app is that
# a fresh sysimage is always built. Question: does precompiling before calling
# juliac change anything?
COPY Project.toml Manifest.toml ./
COPY scripts/ ./scripts/
COPY src/ ./src/

# Build the sysimage against the application's locked project environment.
# RUN /usr/bin/time -v juliac

# RUN /usr/bin/time -v ~/.julia/bin/juliac --output-exe simple --bundle build --trim ./scripts/simple.jl
RUN /usr/bin/time -v ~/.julia/bin/juliac --output-exe run --bundle build --trim=no .

# FROM debian:bookworm-slim AS runtime
# WORKDIR /app
#
# COPY --from=builder /app/build/ /app/build/

# copy the assets only after building the project to allow changes in assets
# while keeping the compilation cache
COPY assets/ ./assets/
COPY configuration/ ./configuration/

ENV JULIA_HEAP_SIZE_HINT=400M

ENTRYPOINT ["build/bin/run"]

# ==========================================
# Stage 2: Minimal runtime
# ==========================================
# FROM julia:1.13 AS runtime
#
# WORKDIR /app
#
# # Copy the locked application environment and application files.
# COPY --from=builder /app/Project.toml /app/Manifest.toml /app/app.jl ./
# COPY --from=builder /app/src/ ./src/
# COPY --from=builder /app/assets/ ./assets/
#
# # Preserve package sources, artifacts, and compiled caches needed at runtime.
# COPY --from=builder /root/.julia/ /root/.julia/
#
# # Copy the generated sysimage.
# COPY --from=builder /app/DemoWebsiteSysimage.so ./DemoWebsiteSysimage.so
#
# EXPOSE 8080
#
# # Keep the lightweight hello-world app.jl as the deployment entry point.
# CMD ["julia", "--startup-file=no", "--project=/app", "--sysimage=/app/DemoWebsiteSysimage.so"]
