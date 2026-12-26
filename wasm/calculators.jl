# The table of the online calculators: one row per calculator. From it, generate.jl makes
# the WebAssembly entries (one per model and output), the probes and the manifest that the
# calculators page reads. Adding a calculator is adding a row here; see "Calculators" in
# CONTRIBUTING.md.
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
    Calculator(id, section, title, doc, inputs, outputs; models = nothing)

A calculator, shown in the tab of `section` (one of [`SECTIONS`](@ref)) of the calculators
page, with a link to the docstring of the function `doc` in the documentation. `models` is a
vector of `"name" => model` pairs to show side by side, one row per model, or `nothing` for a
calculator without models.
"""
struct Calculator
    id::String
    section::String
    title::String
    doc::String
    inputs::Vector{Input}
    outputs::Vector{Output}
    models::Union{Nothing, Vector{Pair{String, Any}}}
end

Calculator(id, section, title, doc, inputs, outputs; models = nothing) =
    Calculator(id, section, title, doc, inputs, collect(Output, outputs),
               models === nothing ? nothing : collect(Pair{String, Any}, models))

"""
    SECTIONS

The sections of the calculators page, one tab each, in order: their ids (the names of the
pages of the documentation) and titles.
"""
const SECTIONS = ["gravity" => "Gravity and extract", "attenuation" => "Attenuation and alcohol",
                  "refractometer" => "Refractometer", "color" => "Color", "bitterness" => "Bitterness",
                  "mash" => "Mash", "boil" => "Boil and volumes", "carbonation" => "Carbonation",
                  "yeast" => "Yeast", "water" => "Water"]

const BITTERNESS_MODELS = ["Tinseth" => Tinseth(), "Rager" => Rager()]
const GRAVITY_MODELS = ["Quadratic" => SugarGravityQuad(), "Rational" => SugarGravity()]
const ABV_MODELS = ["Balling" => Balling(), "Simple" => SimpleABV()]
const REFRACTOMETER_MODELS = ["Terrill cubic" => TerrillCubic(), "Terrill linear" => TerrillLinear()]
const COLOR_MODELS = ["Morey" => Morey(), "Daniels" => Daniels(), "Mosher" => Mosher(),
                      "Druey-Daniels" => DrueyDaniels(), "Druey-Noonan" => DrueyNoonan()]
const SUGARS = ["Sucrose" => Sucrose(), "Glucose" => Glucose(), "Corn sugar" => CornSugar()]
const SALTS = ["Gypsum" => Gypsum(), "Calcium chloride" => CalciumChloride(),
               "Epsom salt" => EpsomSalt(), "Magnesium chloride" => MagnesiumChloride(),
               "Table salt" => TableSalt(), "Baking soda" => BakingSoda(), "Chalk" => Chalk(),
               "Slaked lime" => SlakedLime()]
const ACIDS = ["Lactic acid 88%" => LacticAcid(), "Phosphoric acid 10%" => PhosphoricAcid()]

# the concentration of a salt's ion, in mg/L
_ion(s, g, L, k) = ustrip(u"mg/L", getfield(ions(s, g * u"g", L * u"L"), k))

# a grist of a pale base malt (default distilled water pH and buffering) and a specialty malt
_grist(base, spec, spec_ph) =
    [(mass = base * u"kg", di_ph = BASE_MALT_DI_PH, buffering = MALT_BUFFERING),
     (mass = spec * u"kg", di_ph = spec_ph, buffering = MALT_BUFFERING)]

const CALCULATORS = Calculator[

# ---- Bitterness

Calculator("utilization", "bitterness", "Utilization of alpha acids", "utilization",
    [Input("gravity", "Boil gravity", "sg", 1.050, 1.000, 1.150, 0.001),
     Input("time", "Boil time", "min", 60, 0, 120, 1)],
    [Output("utilization", "Utilization", "%", 1,
            (m, sg, t) -> 100 * utilization(m, sg * u"sg", t * u"minute"))];
    models = BITTERNESS_MODELS),

Calculator("isomerization", "bitterness", "Isomerization below boiling", "isomerization_factor",
    [Input("temperature", "Temperature", "°C", 90, 40, 100, 1)],
    [Output("rate", "Rate of isomerization", "1/min", 5,
            T -> ustrip(u"minute^-1", isomerization_rate(T * u"°C"))),
     Output("factor", "Relative to boiling (100 °C)", "", 3,
            T -> isomerization_factor(T * u"°C"))]),

Calculator("alpha_acid_mass", "bitterness", "Mass of alpha acids", "alpha_acid_mass",
    [Input("mass", "Hops", "g", 30, 0, 1000, 1),
     Input("alpha", "Alpha acids", "%", 10, 0, 25, 0.1)],
    [Output("alpha_acids", "Alpha acids", "g", 2,
            (g, a) -> ustrip(u"g", alpha_acid_mass(g * u"g", a * u"percent")))]),

Calculator("ibu", "bitterness", "Bitterness of a hop addition", "ibu",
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


# ---- Gravity and extract

Calculator("sg_to_plato", "gravity", "From specific gravity to degrees Plato", "plato",
    [Input("gravity", "Gravity", "sg", 1.050, 1.000, 1.150, 0.001)],
    [Output("plato", "Gravity", "°P", 2, (m, sg) -> ustrip(u"°P", plato(sg * u"sg"; eq = m)))];
    models = GRAVITY_MODELS),

Calculator("plato_to_sg", "gravity", "From degrees Plato to specific gravity", "specific_gravity",
    [Input("plato", "Gravity", "°P", 12, 0, 35, 0.1)],
    [Output("sg", "Gravity", "sg", 4, (m, p) -> ustrip(u"sg", specific_gravity(p * u"°P"; eq = m)))];
    models = GRAVITY_MODELS),

Calculator("extract_mass", "gravity", "Extract in a wort", "extract_mass",
    [Input("volume", "Volume", "L", 20, 0, 1000, 1),
     Input("plato", "Gravity", "°P", 12, 0, 35, 0.1)],
    [Output("extract", "Extract", "kg", 3,
            (m, v, p) -> ustrip(u"kg", extract_mass(v * u"L", p * u"°P"; eq = m)))];
    models = GRAVITY_MODELS),

Calculator("gravity_from_extract", "gravity", "Gravity of a wort from its extract", "gravity_from_extract",
    [Input("extract", "Extract", "kg", 2.5, 0, 200, 0.01),
     Input("volume", "Volume", "L", 20, 1, 1000, 1)],
    [Output("plato", "Gravity", "°P", 2,
            (m, e, v) -> ustrip(u"°P", gravity_from_extract(e * u"kg", v * u"L"; eq = m)))];
    models = GRAVITY_MODELS),

Calculator("volume_for_gravity", "gravity", "Dilution or concentration to a target gravity", "volume_for_gravity",
    [Input("volume", "Volume", "L", 20, 1, 1000, 1),
     Input("gravity", "Gravity", "sg", 1.060, 1.000, 1.150, 0.001),
     Input("target", "Target gravity", "sg", 1.050, 1.001, 1.150, 0.001)],
    [Output("volume", "Final volume", "L", 2,
            (m, v, sg, t) -> ustrip(u"L", volume_for_gravity(v * u"L", sg * u"sg", t * u"sg"; eq = m)))];
    models = GRAVITY_MODELS),

Calculator("solution", "gravity", "Wort from water and extract", "solution_volume",
    [Input("water", "Water", "L", 20, 0, 1000, 1),
     Input("extract", "Extract", "kg", 2.5, 0, 200, 0.01)],
    [Output("plato", "Gravity", "°P", 2,
            (m, w, e) -> ustrip(u"°P", solution_gravity(w * u"L", e * u"kg"; eq = m))),
     Output("volume", "Volume", "L", 2,
            (m, w, e) -> ustrip(u"L", solution_volume(w * u"L", e * u"kg"; eq = m)))];
    models = GRAVITY_MODELS),

Calculator("hydrometer_correction", "gravity", "Hydrometer temperature correction", "hydrometer_correction",
    [Input("reading", "Reading", "sg", 1.046, 0.990, 1.150, 0.001),
     Input("temperature", "Temperature of the sample", "°C", 30, 0, 60, 0.5),
     Input("calibration", "Calibration temperature", "°C", 20, 10, 25, 0.5)],
    [Output("gravity", "Corrected gravity", "sg", 4,
            (r, t, c) -> ustrip(u"sg", hydrometer_correction(r * u"sg", t * u"°C";
                                                            calibration = c * u"°C")))]),

Calculator("potential_from_yield", "gravity", "Potential of a fermentable from its yield", "potential_from_yield",
    [Input("yield", "Yield", "%", 80, 0, 100, 0.5)],
    [Output("potential", "Potential", "sg", 4,
            y -> ustrip(u"sg", potential_from_yield(y * u"percent")))]),

Calculator("yield_from_potential", "gravity", "Yield of a fermentable from its potential", "yield_from_potential",
    [Input("potential", "Potential", "sg", 1.037, 1.000, 1.047, 0.001)],
    [Output("yield", "Yield", "%", 1,
            p -> ustrip(u"percent", yield_from_potential(p * u"sg")))]),

Calculator("potential_extract", "gravity", "Potential extract of a fermentable", "potential_extract",
    [Input("mass", "Fermentable", "kg", 5, 0, 500, 0.1),
     Input("yield", "Yield (dry basis)", "%", 80, 0, 100, 0.5),
     Input("moisture", "Moisture", "%", 4, 0, 20, 0.1)],
    [Output("extract", "Extract", "kg", 3,
            (g, y, w) -> ustrip(u"kg", potential_extract(g * u"kg", y * u"percent";
                                                        moisture = w * u"percent")))]),

# ---- Attenuation and alcohol

Calculator("attenuation", "attenuation", "Attenuation and real extract", "apparent_attenuation",
    [Input("og", "Original gravity", "sg", 1.050, 1.001, 1.150, 0.001),
     Input("fg", "Final gravity", "sg", 1.010, 0.990, 1.150, 0.001)],
    [Output("apparent", "Apparent attenuation", "%", 1,
            (og, fg) -> ustrip(u"percent", apparent_attenuation(og * u"sg", fg * u"sg"))),
     Output("real", "Real attenuation", "%", 1,
            (og, fg) -> ustrip(u"percent", real_attenuation(og * u"sg", fg * u"sg"))),
     Output("real_extract", "Real extract", "°P", 2,
            (og, fg) -> ustrip(u"°P", real_extract(og * u"sg", fg * u"sg"))),
     Output("abw", "Alcohol by weight", "%", 2,
            (og, fg) -> ustrip(u"percent", abw(og * u"sg", fg * u"sg")))]),

Calculator("abv", "attenuation", "Alcohol by volume", "abv",
    [Input("og", "Original gravity", "sg", 1.050, 1.001, 1.150, 0.001),
     Input("fg", "Final gravity", "sg", 1.010, 0.990, 1.150, 0.001)],
    [Output("abv", "Alcohol by volume", "%", 2,
            (m, og, fg) -> ustrip(u"percent", abv(m, og * u"sg", fg * u"sg")))];
    models = ABV_MODELS),

Calculator("final_gravity", "attenuation", "Final gravity from the attenuation", "final_gravity",
    [Input("og", "Original gravity", "sg", 1.050, 1.001, 1.150, 0.001),
     Input("attenuation", "Apparent attenuation", "%", 75, 0, 100, 0.5)],
    [Output("fg", "Final gravity", "sg", 4,
            (og, a) -> ustrip(u"sg", final_gravity(og * u"sg", a * u"percent")))]),

Calculator("apparent_extract", "attenuation", "Apparent extract from the real extract", "apparent_extract",
    [Input("oe", "Original extract", "°P", 15, 0.1, 35, 0.1),
     Input("re", "Real extract", "°P", 5.85, 0, 35, 0.01)],
    [Output("ae", "Apparent extract", "°P", 2,
            (oe, re) -> ustrip(u"°P", apparent_extract(oe * u"°P", re * u"°P")))]),

Calculator("real_extract_from_abw", "attenuation", "Real extract from the alcohol by weight", "real_extract_from_abw",
    [Input("oe", "Original extract", "°P", 15, 0.1, 35, 0.1),
     Input("abw", "Alcohol by weight", "%", 4.8, 0, 20, 0.01)],
    [Output("re", "Real extract", "°P", 2,
            (oe, w) -> ustrip(u"°P", real_extract_from_abw(oe * u"°P", w * u"percent")))]),

Calculator("calories", "attenuation", "Calories of a beer", "calories",
    [Input("og", "Original gravity", "sg", 1.060, 1.001, 1.150, 0.001),
     Input("fg", "Final gravity", "sg", 1.015, 0.990, 1.150, 0.001),
     Input("volume", "Volume", "mL", 330, 0, 2000, 10)],
    [Output("energy", "Energy", "kcal", 0,
            (og, fg, v) -> ustrip(u"kcal", calories(og * u"sg", fg * u"sg", v * u"mL")))]),

# ---- Refractometer

Calculator("refractometer_gravity", "refractometer", "Gravity of an unfermented wort", "refractometer_gravity",
    [Input("reading", "Reading", "Brix", 12, 0, 35, 0.1),
     Input("wcf", "Wort correction factor", "", 1.04, 0.9, 1.2, 0.01)],
    [Output("plato", "Gravity", "°P", 2,
            (r, w) -> ustrip(u"°P", refractometer_gravity(r * u"Brix"; wcf = w)))]),

Calculator("refractometer_final_gravity", "refractometer", "Final gravity from refractometer readings", "refractometer_final_gravity",
    [Input("initial", "Reading before fermentation", "Brix", 12, 0, 35, 0.1),
     Input("final", "Reading of the beer", "Brix", 6.5, 0, 35, 0.1),
     Input("wcf", "Wort correction factor", "", 1.04, 0.9, 1.2, 0.01)],
    [Output("fg", "Final gravity", "sg", 4,
            (m, i, f, w) -> ustrip(u"sg", refractometer_final_gravity(m, i * u"Brix", f * u"Brix"; wcf = w)))];
    models = REFRACTOMETER_MODELS),

# ---- Color

Calculator("mcu", "color", "Malt color units", "mcu",
    [Input("mass", "Grain", "kg", 4, 0, 500, 0.1),
     Input("color", "Color of the grain", "°L", 3, 1, 600, 1),
     Input("volume", "Volume of wort", "L", 20, 1, 1000, 1)],
    [Output("mcu", "Malt color units", "MCU", 2,
            (g, c, v) -> mcu(g * u"kg", c * u"°L", v * u"L"))]),

Calculator("srm", "color", "Color from malt color units", "srm",
    [Input("mcu", "Malt color units", "MCU", 10, 0, 200, 0.5)],
    [Output("srm", "Color", "SRM", 1, (m, x) -> ustrip(u"SRM", srm(m, x))),
     Output("ebc", "Color", "EBC", 1, (m, x) -> ustrip(u"EBC", srm(m, x)))];
    models = COLOR_MODELS),

Calculator("wort_color", "color", "Color of a wort from its grains", "wort_color",
    [Input("mass1", "Grain 1", "kg", 4, 0, 500, 0.1),
     Input("color1", "Color of grain 1", "°L", 3, 1, 600, 1),
     Input("mass2", "Grain 2", "kg", 0.3, 0, 500, 0.05),
     Input("color2", "Color of grain 2", "°L", 60, 1, 600, 1),
     Input("mass3", "Grain 3", "kg", 0, 0, 500, 0.05),
     Input("color3", "Color of grain 3", "°L", 300, 1, 600, 1),
     Input("volume", "Volume of wort", "L", 20, 1, 1000, 1)],
    [Output("srm", "Color", "SRM", 1,
            (m, g1, c1, g2, c2, g3, c3, v) -> ustrip(u"SRM", wort_color(m,
                [g1 * u"kg" => c1 * u"°L", g2 * u"kg" => c2 * u"°L", g3 * u"kg" => c3 * u"°L"], v * u"L")))];
    models = COLOR_MODELS),

Calculator("srm_rgb", "color", "Color for display", "srm_rgb",
    [Input("srm", "Color", "SRM", 10, 1, 40, 0.5)],
    [Output("r", "Red", "", 0, x -> Float64(srm_rgb(x * u"SRM")[1])),
     Output("g", "Green", "", 0, x -> Float64(srm_rgb(x * u"SRM")[2])),
     Output("b", "Blue", "", 0, x -> Float64(srm_rgb(x * u"SRM")[3]))]),

# ---- Mash

Calculator("strike_temperature", "mash", "Strike water temperature", "strike_temperature",
    [Input("target", "Mash temperature", "°C", 67, 30, 80, 0.5),
     Input("grain_temperature", "Grain temperature", "°C", 20, 0, 40, 0.5),
     Input("water", "Water", "L", 15, 1, 1000, 0.5),
     Input("grain", "Grain", "kg", 5, 0, 500, 0.1),
     Input("grain_heat", "Specific heat of the grain (relative)", "", GRAIN_HEAT, 0.2, 0.6, 0.01)],
    [Output("strike", "Strike water", "°C", 1,
            (t, tg, w, g, c) -> ustrip(u"°C", strike_temperature(t * u"°C", tg * u"°C", w * u"L",
                                                                 g * u"kg"; grain_heat = c)))]),

Calculator("infusion_volume", "mash", "Infusion to raise the mash temperature", "infusion_volume",
    [Input("current", "Mash temperature", "°C", 50, 30, 80, 0.5),
     Input("target", "Target temperature", "°C", 67, 30, 80, 0.5),
     Input("water", "Water in the mash", "L", 15, 1, 1000, 0.5),
     Input("grain", "Grain", "kg", 5, 0, 500, 0.1),
     Input("infusion_temperature", "Infusion temperature", "°C", 100, 60, 100, 0.5)],
    [Output("volume", "Infusion", "L", 2,
            (t1, t2, w, g, ti) -> ustrip(u"L", infusion_volume(t1 * u"°C", t2 * u"°C", w * u"L",
                                                               g * u"kg"; infusion_temperature = ti * u"°C")))]),

Calculator("mash_volume", "mash", "Thickness and volume of a mash", "mash_volume",
    [Input("water", "Water", "L", 15, 0, 1000, 0.5),
     Input("grain", "Grain", "kg", 5, 0.1, 500, 0.1),
     Input("displacement", "Displacement of the grain", "L/kg", 0.67, 0.5, 1, 0.01)],
    [Output("thickness", "Thickness", "L/kg", 2,
            (w, g, d) -> ustrip(u"L/kg", mash_thickness(w * u"L", g * u"kg"))),
     Output("volume", "Volume of the mash", "L", 2,
            (w, g, d) -> ustrip(u"L", mash_volume(w * u"L", g * u"kg"; displacement = d * u"L/kg")))]),

Calculator("grain_absorption", "mash", "Liquid retained by the grain", "grain_absorption",
    [Input("grain", "Grain", "kg", 5, 0, 500, 0.1),
     Input("rate", "Absorption", "L/kg", 1.0, 0.5, 1.5, 0.01)],
    [Output("volume", "Retained", "L", 2,
            (g, r) -> ustrip(u"L", grain_absorption(g * u"kg"; rate = r * u"L/kg")))]),

Calculator("moisture_water", "mash", "Water brought by the moisture of the grain", "moisture_water",
    [Input("grain", "Grain", "kg", 5, 0, 500, 0.1),
     Input("moisture", "Moisture", "%", 4, 0, 20, 0.1)],
    [Output("volume", "Water", "L", 3,
            (g, w) -> ustrip(u"L", moisture_water(g * u"kg", w * u"percent")))]),

# ---- Boil and volumes

Calculator("water_density", "boil", "Density of water", "water_density",
    [Input("temperature", "Temperature", "°C", 20, 0, 100, 0.5)],
    [Output("density", "Density", "kg/L", 5,
            T -> ustrip(u"kg/L", water_density(T * u"°C")))]),

Calculator("volume_at_temperature", "boil", "Volume at another temperature", "volume_at_temperature",
    [Input("volume", "Volume", "L", 25, 0, 1000, 0.5),
     Input("from", "Measured at", "°C", 100, 0, 100, 0.5),
     Input("to", "Volume at", "°C", 20, 0, 100, 0.5)],
    [Output("volume", "Volume", "L", 2,
            (v, a, b) -> ustrip(u"L", volume_at_temperature(v * u"L", a * u"°C", b * u"°C")))]),

Calculator("evaporation_rate", "boil", "Evaporation at a rate in liters per hour", "evaporated_volume",
    [Input("volume", "Volume before the boil", "L", 25, 0, 1000, 0.5),
     Input("rate", "Evaporation rate", "L/h", 4, 0, 50, 0.1),
     Input("time", "Boil time", "min", 60, 0, 180, 1)],
    [Output("evaporated", "Evaporated", "L", 2,
            (v, r, t) -> ustrip(u"L", evaporated_volume(v * u"L", r * u"L/hr", t * u"minute")))]),

Calculator("evaporation_fraction", "boil", "Evaporation at a fraction per hour", "evaporated_volume",
    [Input("volume", "Volume before the boil", "L", 25, 0, 1000, 0.5),
     Input("rate", "Evaporation rate", "%/h", 10, 0, 50, 0.5),
     Input("time", "Boil time", "min", 60, 0, 180, 1)],
    [Output("evaporated", "Evaporated", "L", 2,
            (v, r, t) -> ustrip(u"L", evaporated_volume(v * u"L", r * u"percent/hr", t * u"minute")))]),

# ---- Carbonation

Calculator("residual_co2", "carbonation", "Residual CO₂ after fermentation", "residual_co2",
    [Input("temperature", "Highest temperature after fermentation", "°C", 20, 0, 30, 0.5)],
    [Output("co2", "Residual CO₂", "vols", 2,
            T -> ustrip(u"volsCO2", residual_co2(T * u"°C")))]),

Calculator("priming_sugar", "carbonation", "Priming sugar", "priming_sugar",
    [Input("volume", "Beer", "L", 20, 0, 1000, 0.5),
     Input("target", "Target carbonation", "vols", 2.5, 1, 4.5, 0.05),
     Input("temperature", "Highest temperature after fermentation", "°C", 20, 0, 30, 0.5)],
    [Output("sugar", "Sugar", "g", 1,
            (s, v, c, T) -> ustrip(u"g", priming_sugar(s, v * u"L", c * u"volsCO2", T * u"°C"))),
     Output("yield", "CO₂ per g of sugar", "g", 3, (s, v, c, T) -> co2_yield(s))];
    models = SUGARS),

Calculator("carbonation_pressure", "carbonation", "Pressure for forced carbonation", "carbonation_pressure",
    [Input("level", "Carbonation", "vols", 2.5, 1, 4.5, 0.05),
     Input("temperature", "Temperature", "°C", 4, 0, 25, 0.5)],
    [Output("pressure", "Gauge pressure", "psi", 1,
            (c, T) -> ustrip(u"psi", carbonation_pressure(c * u"volsCO2", T * u"°C"))),
     Output("bar", "Gauge pressure", "bar", 2,
            (c, T) -> ustrip(u"bar", carbonation_pressure(c * u"volsCO2", T * u"°C")))]),

Calculator("carbonation_level", "carbonation", "Carbonation under a pressure", "carbonation_level",
    [Input("pressure", "Gauge pressure", "psi", 12, 0, 40, 0.5),
     Input("temperature", "Temperature", "°C", 4, 0, 25, 0.5)],
    [Output("level", "Carbonation", "vols", 2,
            (p, T) -> ustrip(u"volsCO2", carbonation_level(p * u"psi", T * u"°C")))]),

# ---- Yeast

Calculator("pitch_cells", "yeast", "Yeast cells to pitch", "pitch_cells",
    [Input("volume", "Wort", "L", 20, 0, 1000, 0.5),
     Input("plato", "Gravity", "°P", 12, 0, 35, 0.1),
     Input("rate", "Pitch rate (million cells/mL/°P)", "", 0.75, 0.25, 2, 0.05)],
    [Output("cells", "Cells", "billion", 0,
            (v, p, r) -> pitch_cells(v * u"L", p * u"°P"; rate = r) / 1e9)]),

# ---- Water

Calculator("alkalinity", "water", "Alkalinity and hardness", "alkalinity",
    [Input("bicarbonate", "Bicarbonate", "mg/L", 122, 0, 1000, 1),
     Input("calcium", "Calcium", "mg/L", 50, 0, 500, 1),
     Input("magnesium", "Magnesium", "mg/L", 10, 0, 200, 1)],
    [Output("alkalinity", "Alkalinity (as CaCO₃)", "mg/L", 1,
            (b, c, m) -> ustrip(u"mg/L", alkalinity(b * u"mg/L"))),
     Output("calcium_hardness", "Calcium hardness (as CaCO₃)", "mg/L", 1,
            (b, c, m) -> ustrip(u"mg/L", calcium_hardness(c * u"mg/L"))),
     Output("magnesium_hardness", "Magnesium hardness (as CaCO₃)", "mg/L", 1,
            (b, c, m) -> ustrip(u"mg/L", magnesium_hardness(m * u"mg/L")))]),

Calculator("residual_alkalinity", "water", "Residual alkalinity", "residual_alkalinity",
    [Input("alkalinity", "Alkalinity (as CaCO₃)", "mg/L", 100, 0, 1000, 1),
     Input("calcium", "Calcium", "mg/L", 50, 0, 500, 1),
     Input("magnesium", "Magnesium", "mg/L", 10, 0, 200, 1)],
    [Output("ra", "Residual alkalinity (as CaCO₃)", "mg/L", 1,
            (a, c, m) -> ustrip(u"mg/L", residual_alkalinity(a * u"mg/L", c * u"mg/L", m * u"mg/L"))),
     Output("mEq", "Residual alkalinity", "mEq/L", 2,
            (a, c, m) -> milliequivalents(residual_alkalinity(a * u"mg/L", c * u"mg/L", m * u"mg/L")))]),

Calculator("ions", "water", "Ions added by a salt", "ions",
    [Input("mass", "Salt", "g", 1, 0, 100, 0.1),
     Input("volume", "Water", "L", 20, 1, 1000, 1)],
    [Output("calcium", "Ca", "mg/L", 1, (s, g, L) -> _ion(s, g, L, :calcium)),
     Output("magnesium", "Mg", "mg/L", 1, (s, g, L) -> _ion(s, g, L, :magnesium)),
     Output("sodium", "Na", "mg/L", 1, (s, g, L) -> _ion(s, g, L, :sodium)),
     Output("chloride", "Cl", "mg/L", 1, (s, g, L) -> _ion(s, g, L, :chloride)),
     Output("sulfate", "SO₄", "mg/L", 1, (s, g, L) -> _ion(s, g, L, :sulfate)),
     Output("alkalinity", "Alkalinity (as CaCO₃)", "mg/L", 1, (s, g, L) -> _ion(s, g, L, :alkalinity))];
    models = SALTS),

Calculator("acid_milliequivalents", "water", "Milliequivalents of an acid", "acid_milliequivalents",
    [Input("volume", "Acid", "mL", 1, 0, 100, 0.1),
     Input("ph", "pH of the mash", "", 5.4, 4.5, 6.5, 0.05)],
    [Output("mEq", "Protons", "mEq", 2,
            (a, v, ph) -> acid_milliequivalents(a, v * u"mL"; ph = ph))];
    models = ACIDS),

Calculator("mash_ph", "water", "Estimated pH of a mash", "mash_ph",
    [Input("base", "Pale base malt", "kg", 5, 0, 500, 0.1),
     Input("specialty", "Specialty malt", "kg", 0, 0, 100, 0.05),
     Input("specialty_ph", "Distilled water pH of the specialty malt", "", 4.5, 3.5, 6, 0.05),
     Input("water", "Mash water", "L", 15, 1, 1000, 0.5),
     Input("ra", "Residual alkalinity (as CaCO₃)", "mg/L", 50, -200, 400, 1),
     Input("lactic", "Lactic acid 88%", "mL", 0, 0, 50, 0.1)],
    [Output("ph", "Mash pH", "", 2,
            (b, s, sph, w, ra, l) -> mash_ph(_grist(b, s, sph), w * u"L", ra * u"mg/L";
                                             acids = [LacticAcid() => l * u"mL"]))]),

]
