# The probes: compiles the module of each section (or of the sections named in ARGS), runs
# every entry in Node at the points of `points` (the defaults and three points inside the
# ranges) and compares the results with native Julia. Run with
# `julia --project=wasm wasm/run.jl [sections...]` from the package folder; it exits with an
# error if a module does not compile or a result differs from native.

include("generate.jl")

const BUILD = joinpath(@__DIR__, "build")
mkpath(BUILD)

# the native result of a call, or nothing if it throws (the wasm entry then throws too);
# the entries were defined after this script started, hence `invokelatest`
_native(f, args) = try Base.invokelatest(f, args...) catch; nothing end

# a result as run.mjs writes it: a number, nothing (it threw) or the string of a non-finite
_wasm(x) = x === nothing ? nothing : x isa String ? parse(Float64, x) : Float64(x)

function probe(section)
    bytes, entries, t = try
        compile_section(section)
    catch err
        err isa WasmTarget.RejectionError || rethrow()
        file = joinpath(BUILD, section * ".rejection.txt")
        write(file, sprint(showerror, err))
        println("$section: REJECTED, see $file")
        return false
    end
    file = joinpath(BUILD, section * ".wasm")
    write(file, bytes)
    funcs = Dict(entries)
    calls = Tuple{String, Vector{Float64}}[]
    for c in calculators(section), (m, _) in _models(c), o in c.outputs, p in points(c)
        push!(calls, (export_name(c, m, o), p))
    end
    callsfile = joinpath(BUILD, section * ".calls.json")
    write(callsfile, "[" * join(("[" * _json(n) * "," * _json(collect(p)) * "]" for (n, p) in calls), ",") * "]")
    out = read(`node $(joinpath(@__DIR__, "run.mjs")) $file $callsfile`, String)
    wasm = _wasm.(_parse_list(out))
    bad = 0
    for ((name, args), w) in zip(calls, wasm)
        native = _native(funcs[name], args)
        if !(native === w || (native isa Float64 && w isa Float64 && isnan(native) && isnan(w)))
            bad += 1
            println("  $name$(Tuple(args)): native $native, wasm $w")
        end
    end
    println("$section: $(length(entries)) entries, $(length(bytes)) bytes, compiled in ",
            round(t; digits = 1), " s; $(length(calls)) calls, ",
            bad == 0 ? "all identical to native" : "$bad DIFFERENT")
    return bad == 0
end

# the list of numbers, nulls and strings printed by run.mjs
_parse_list(s) = [x == "null" ? nothing : startswith(x, "\"") ? strip(x, '"') : parse(Float64, x)
                  for x in split(strip(strip(s), ['[', ']']), ",")]

sections = isempty(ARGS) ? SECTION_IDS : ARGS
ok = [probe(s) for s in sections]
all(ok) || exit(1)
