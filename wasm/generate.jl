# Everything generated from the table of calculators.jl: the WebAssembly entries, the
# modules (one per section), the points where the probes compare them with native Julia,
# and the manifest read by the calculators page. Included by build.jl and run.jl.

using WasmTarget
include("calculators.jl")

"""
    Entries

The generated entries: one function per calculator, model and output, with one Float64
argument per input, returning a Float64. Each one calls a single model, so nothing is
dispatched at run time.
"""
module Entries end

# the models of a calculator, or a single unnamed "model" for a calculator without them
_models(c::Calculator) = c.models === nothing ? Pair{String, Any}["" => nothing] : c.models

# the name of the entry of a calculator, model and output: `ibu__Tinseth__ibu`; the name of
# the model keeps only its letters, digits and underscores (`Lactic acid 88%` gives
# `Lactic_acid_88_`)
export_name(c::Calculator, model::String, o::Output) =
    isempty(model) ? "$(c.id)__$(o.name)" :
    "$(c.id)__$(replace(model, r"[^A-Za-z0-9_]" => "_"))__$(o.name)"

# defines the entries of a calculator in `Entries`, returning their names and functions
function define_entries(c::Calculator)
    args = [Symbol(:x, i) for i in eachindex(c.inputs)]
    sig = [:($a::Float64) for a in args]
    entries = Pair{String, Function}[]
    for (mname, m) in _models(c), o in c.outputs
        name = export_name(c, mname, o)
        call = m === nothing ? :($(o.f)($(args...))) : :($(o.f)($m, $(args...)))
        f = Core.eval(Entries, :($(Symbol(name))($(sig...)) = Float64($call)))
        push!(entries, name => f)
    end
    return entries
end

# the ids of the sections that have calculators, in the order of the tabs
const SECTION_IDS = [s for (s, _) in SECTIONS if any(c -> c.section == s, CALCULATORS)]
let unknown = setdiff(unique(c.section for c in CALCULATORS), first.(SECTIONS))
    isempty(unknown) || error("calculators of sections not in SECTIONS: $unknown")
end

calculators(section) = [c for c in CALCULATORS if c.section == section]

"""
    compile_section(section) -> (bytes, entries, seconds)

The WebAssembly module of the calculators of `section`, with all their entries.
"""
function compile_section(section)
    entries = Pair{String, Function}[]
    for c in calculators(section)
        append!(entries, define_entries(c))
    end
    wentries = [WasmTarget.Entry(f, ntuple(_ -> Float64, _arity(f)); name)
                for (name, f) in entries]
    t0 = time()
    bytes = WasmTarget.compile(wentries; config = WasmTarget.Config(exception_mode = :control))
    return bytes, entries, time() - t0
end

_arity(f) = length(only(methods(f)).sig.parameters) - 1

"""
    points(c::Calculator)

The inputs where the probes compare an entry with native Julia: the defaults, and the
points at a quarter, half and three quarters of every range.
"""
points(c::Calculator) = vcat([[i.default for i in c.inputs]],
                              [[i.min + q * (i.max - i.min) for i in c.inputs] for q in (0.25, 0.5, 0.75)])

# ---- The manifest, a small JSON file written by hand (no dependency)

_json(x::AbstractString) = "\"" * escape_string(x) * "\""
_json(x::Real) = isinteger(x) && abs(x) < 1e15 ? string(Int(x)) : repr(Float64(x))
_json(x::Nothing) = "null"
_json(x::AbstractVector) = "[" * join(map(_json, x), ",") * "]"
_json(x::AbstractDict) = "{" * join((_json(string(k)) * ":" * _json(v) for (k, v) in x), ",") * "}"
_json(x::NamedTuple) = _json(Dict(pairs(x)))

"""
    manifest(sizes; docs, version, commit)

The manifest read by the calculators page: the tabs (sections, in order, with their
calculators), and for each calculator its module, title, docstring (`doc`), inputs, outputs,
models and the names of its entries (one row per model, one column per output). `sizes` has
the size of the module of each section; `docs` is the URL of the documentation the
calculators link to, and `version` and `commit` say which code the modules were built from.
"""
function manifest(sizes; docs::String, version::String, commit::String)
    calcs = Dict{String, Any}()
    for c in CALCULATORS
        calcs[c.id] = (
            module_ = c.section,
            title = c.title,
            doc = c.doc,
            inputs = [(name = i.name, label = i.label, unit = i.unit, default = i.default,
                       min = i.min, max = i.max, step = i.step) for i in c.inputs],
            outputs = [(name = o.name, label = o.label, unit = o.unit, digits = o.digits)
                       for o in c.outputs],
            models = c.models === nothing ? nothing : first.(c.models),
            exports = [[export_name(c, m, o) for o in c.outputs] for (m, _) in _models(c)],
        )
    end
    modules = Dict(s => (file = s * ".wasm", bytes = sizes[s]) for s in SECTION_IDS)
    sections = [(id = s, title = t, calculators = [c.id for c in CALCULATORS if c.section == s])
                for (s, t) in SECTIONS if s in SECTION_IDS]
    # `module` is a keyword in Julia, hence `module_` above
    return replace(_json((docs = docs, version = version, commit = commit, sections = sections,
                          modules = modules, calculators = calcs)), "\"module_\"" => "\"module\"")
end
