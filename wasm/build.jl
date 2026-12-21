# Builds the WebAssembly modules of the calculators (one per section) and their manifest,
# for the documentation: `julia --project=wasm wasm/build.jl DIR` writes `DIR/<section>.wasm`
# and `DIR/calculators.json`. docs/make.jl runs it into docs/src/assets/calculators.

include("generate.jl")

const OUT = isempty(ARGS) ? joinpath(@__DIR__, "build") : ARGS[1]
mkpath(OUT)

t0 = time()
sizes = Dict{String, Int}()
for section in SECTIONS
    bytes, entries, t = compile_section(section)
    write(joinpath(OUT, section * ".wasm"), bytes)
    sizes[section] = length(bytes)
    println("$section: $(length(entries)) entries, $(length(bytes)) bytes, compiled in ",
            round(t; digits = 1), " s")
end
write(joinpath(OUT, "calculators.json"), manifest(sizes))
println("all the calculators built in ", round(time() - t0; digits = 1), " s, into $OUT")
