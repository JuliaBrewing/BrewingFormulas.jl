# Contributing to BrewingFormulas

## Formulas

Each formula is credited in its docstring, with its references, and listed in
`REFERENCES.md`, which says how each attribution was checked; a formula whose original source
was not found is marked as such. Alternative empirical formulas are *models*, singleton types
selected by dispatch. Each function has tests in `test/runtests.jl`, and the examples of its
docstring are doctests.

## Calculators

The [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/) run
the formulas of the package in the reader's browser, compiled to WebAssembly with
[WasmTarget.jl](https://github.com/GroupTherapyOrg/WasmTarget.jl), so the numbers on the page
come from the same code as the package. They are a page of their own, with one tab per section
of the documentation, built and published apart from the documentation.

All of them are described by one table, `CALCULATORS` in `wasm/calculators.jl`, with the tabs
in `SECTIONS`. From it, `wasm/generate.jl` makes:

- the **entries**: one function per calculator, model and output, with one `Float64` argument
  per input, in the fixed unit of the input, returning a `Float64` in the unit of the output.
  Each entry calls a single model, so nothing is dispatched at run time;
- one **module** per section, with the entries of its calculators;
- the **probes**, which run every entry in Node and compare it with native Julia;
- the **manifest**, `calculators.json`, which the page (`wasm/site/`) reads to build the tabs
  and the form of each calculator.

The JavaScript (`wasm/site/calculators.js`) only builds the page, calls the entries and
formats the numbers: the units and the formulas are all in Julia.

### Adding a calculator

1. Add a row to `CALCULATORS` in `wasm/calculators.jl`:

   ```julia
   Calculator("ibu", "bitterness", "Bitterness of a hop addition", "ibu",
       [Input("mass", "Hops", "g", 30, 0, 1000, 1),          # name, label, unit, default, min, max, step
        ...],
       [Output("ibu", "Bitterness", "IBU", 1,                # name, label, unit, digits, f
               (m, g, a, sg, t, v, f) -> ustrip(u"IBU", ibu(m, g * u"g", ...)))];
       models = ["Tinseth" => Tinseth(), "Rager" => Rager()]),
   ```

   The arguments are its id, its section (a tab, see `SECTIONS`), its title and the function
   whose docstring it links to. The function `f` of an output takes the inputs in their order,
   preceded by the model for a calculator with `models`, gives them their units, calls the
   formula and returns a `Float64` in the unit of the output. The units of the inputs are the
   fixed ones used in the documentation (g, kg, L, °C, sg, °P, %, ...).
2. Run the probes of its section, `julia --project=wasm wasm/run.jl bitterness`, which must
   compile it and give results identical to native Julia.
3. See it on the page: `julia --project=wasm wasm/build.jl`, then serve `wasm/dist/` (e.g.
   `python3 -m http.server -d wasm/dist`) and open it.

A new section is a new pair in `SECTIONS`; its module is made from the rows with that section.

### What keeps a formula compilable

WasmTarget compiles a closed world: every call must be resolved when the code is compiled.
On the path of an entry:

- **No call on a value of an abstract type**, and no `Any` (no `Vector{Any}`, `Dict{String,
  Any}` or untyped containers). A choice among types is a chain of `isa` over a closed set,
  calling the function on a concrete type.
- **Concrete return types**: a function returning a union of many types is widened by
  inference to an abstract type.
- **No closure capturing a variable that is reassigned**, which Julia boxes with an unknown
  type (see `mash_ph` in `src/water.jl`, where the sum over the acids is a function of its own).
- **No regex, no logging (`@warn`), no `eval` or `invokelatest`.** A message of an error
  interpolates strings and numbers, not Unitful quantities.

A fix of this kind must keep the results identical; the probes check it. When a formula can't
be compiled without changing its public API, leave its calculator out and open an issue.

### Publishing

The workflow "Publish WASM demo" (`.github/workflows/calculators.yml`) builds the modules, runs
the probes and builds the page:

- on pull requests that change `src/`, `wasm/` or `Project.toml`, without publishing;
- on each release tag, publishing the page as `calculators/` in the `gh-pages` branch, linked
  to the stable documentation;
- when run by hand from `main` (Actions > Publish WASM demo > Run workflow), publishing it
  linked to the development documentation.

The page says which version and commit it was built from. The calculators need WebAssembly GC
and the JavaScript string builtins: Chrome or Edge 130 or later, Firefox 134 or later, or
Safari 26.2 or later; other browsers get a message.
