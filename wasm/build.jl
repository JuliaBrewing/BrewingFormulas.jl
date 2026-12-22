# Builds the online calculators: the page of wasm/site/, the WebAssembly modules (one per
# section) and their manifest, all into one folder, ready to be served as it is:
#
#     julia --project=wasm wasm/build.jl [DIR [DOCS]]
#
# DIR is wasm/dist by default, and DOCS the URL of the documentation the calculators link to,
# by default the development docs. The workflow "Publish WASM demo" (.github/workflows/
# calculators.yml) runs it and publishes DIR as calculators/ in the gh-pages branch.

include("generate.jl")

const OUT = length(ARGS) ≥ 1 ? ARGS[1] : joinpath(@__DIR__, "dist")
const DOCS = length(ARGS) ≥ 2 ? ARGS[2] : "https://juliabrewing.github.io/BrewingFormulas.jl/dev/"
const ROOT = dirname(@__DIR__)

# the version of the package and the commit the modules are built from
const VERSION_ = String(match(r"^version\s*=\s*\"([^\"]+)\""m, read(joinpath(ROOT, "Project.toml"), String))[1])
const COMMIT = get(ENV, "GITHUB_SHA", "")[1:min(end, 7)] |> c -> !isempty(c) ? c :
    try String(readchomp(`git -C $ROOT rev-parse --short HEAD`)) catch; "" end

mkpath(OUT)
t0 = time()
sizes = Dict{String, Int}()
for section in SECTION_IDS
    bytes, entries, t = compile_section(section)
    write(joinpath(OUT, section * ".wasm"), bytes)
    sizes[section] = length(bytes)
    println("$section: $(length(entries)) entries, $(length(bytes)) bytes, compiled in ",
            round(t; digits = 1), " s")
end
write(joinpath(OUT, "calculators.json"),
      manifest(sizes; docs = DOCS, version = VERSION_, commit = COMMIT))
for file in readdir(joinpath(@__DIR__, "site"))
    cp(joinpath(@__DIR__, "site", file), joinpath(OUT, file); force = true)
end
println("the calculators of BrewingFormulas $VERSION_ ($COMMIT) built in ",
        round(time() - t0; digits = 1), " s, into $OUT")
