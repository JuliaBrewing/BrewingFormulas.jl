# The table of the calculators of the documentation: one row per calculator. From it,
# generate.jl makes the WebAssembly entries (one per model and output), the probes and the
# manifest that the pages read. Adding a calculator is adding a row here, and placing it in
# its page with `<div data-calculator="id"></div>`; see "Calculators" in CONTRIBUTING.md.
#
# Every input is a Float64 in the fixed unit of its row, and every output is a Float64 in
# the unit of its output: the function `f` of an output takes the inputs in their order
# (after the model, for a calculator with models), gives them their units, calls the
# formula and strips its result. All the units and formulas are here, in Julia; the page
# only shows the numbers.

using Unitful, UnitfulBrewing, BrewingFormulas

"""
    Input(name, label, unit, default, min, max, step)

An input of a calculator: a number in the fixed `unit` (as shown on the page), with its
`default` value and the range and `step` of the field.
"""
struct Input
    name::String
    label::String
    unit::String
    default::Float64
    min::Float64
    max::Float64
    step::Float64
end

"""
    Output(name, label, unit, digits, f)

An output of a calculator, shown with `digits` decimals in `unit`. `f` computes it from the
inputs (preceded by the model, for a calculator with models), returning a Float64.
"""
struct Output{F}
    name::String
    label::String
    unit::String
    digits::Int
    f::F
end

"""
    Calculator(id, section, title, inputs, outputs, models)

A calculator, placed in the page of `section` by `<div data-calculator="id">`. `models` is
a vector of `"name" => model` pairs to show side by side, one row per model, or `nothing`
for a calculator without models.
"""
struct Calculator
    id::String
    section::String
    title::String
    inputs::Vector{Input}
    outputs::Vector{Output}
    models::Union{Nothing, Vector{Pair{String, Any}}}
end

Calculator(id, section, title, inputs, outputs; models = nothing) =
    Calculator(id, section, title, inputs, collect(Output, outputs),
               models === nothing ? nothing : collect(Pair{String, Any}, models))

const BITTERNESS_MODELS = ["Tinseth" => Tinseth(), "Rager" => Rager()]

const CALCULATORS = Calculator[

# ---- Bitterness

Calculator("utilization", "bitterness", "Utilization of alpha acids",
    [Input("gravity", "Boil gravity", "sg", 1.050, 1.000, 1.150, 0.001),
     Input("time", "Boil time", "min", 60, 0, 120, 1)],
    [Output("utilization", "Utilization", "%", 1,
            (m, sg, t) -> 100 * utilization(m, sg * u"sg", t * u"minute"))];
    models = BITTERNESS_MODELS),

Calculator("isomerization", "bitterness", "Isomerization below boiling",
    [Input("temperature", "Temperature", "°C", 90, 40, 100, 1)],
    [Output("rate", "Rate of isomerization", "1/min", 5,
            T -> ustrip(u"minute^-1", isomerization_rate(T * u"°C"))),
     Output("factor", "Relative to boiling (100 °C)", "", 3,
            T -> isomerization_factor(T * u"°C"))]),

Calculator("alpha_acid_mass", "bitterness", "Mass of alpha acids",
    [Input("mass", "Hops", "g", 30, 0, 1000, 1),
     Input("alpha", "Alpha acids", "%", 10, 0, 25, 0.1)],
    [Output("alpha_acids", "Alpha acids", "g", 2,
            (g, a) -> ustrip(u"g", alpha_acid_mass(g * u"g", a * u"percent")))]),

Calculator("ibu", "bitterness", "Bitterness of a hop addition",
    [Input("mass", "Hops", "g", 30, 0, 1000, 1),
     Input("alpha", "Alpha acids", "%", 10, 0, 25, 0.1),
     Input("gravity", "Boil gravity", "sg", 1.050, 1.000, 1.150, 0.001),
     Input("time", "Boil time", "min", 60, 0, 120, 1),
     Input("volume", "Volume", "L", 20, 1, 1000, 1),
     Input("factor", "Factor (hop form, ...)", "", 1, 0, 2, 0.05)],
    [Output("isoalpha", "Iso-alpha acids", "mg", 0,
            (m, g, a, sg, t, v, f) -> ustrip(u"mg", isomerized_alpha_acids(m, g * u"g",
                a * u"percent", sg * u"sg", t * u"minute"; factor = f))),
     Output("ibu", "Bitterness", "IBU", 1,
            (m, g, a, sg, t, v, f) -> ustrip(u"IBU", ibu(m, g * u"g", a * u"percent",
                sg * u"sg", t * u"minute", v * u"L"; factor = f)))];
    models = BITTERNESS_MODELS),

]
