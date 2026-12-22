# The online calculators

The formulas of BrewingFormulas compiled to WebAssembly with
[WasmTarget.jl](https://github.com/GroupTherapyOrg/WasmTarget.jl), for the
[online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/), a page
with one tab per section that runs them in the reader's browser. This folder is its own
environment, not a dependency of the package.

| File | What |
|:-----|:-----|
| `calculators.jl` | the table of the calculators: one row per calculator, with its inputs, outputs, models and docstring, and the tabs (`SECTIONS`) |
| `generate.jl` | what is generated from the table: the entries, the modules (one per section), the probe points and the manifest |
| `build.jl` | builds the page into `wasm/dist/`: the modules, the manifest and the files of `site/` |
| `site/` | the page: `index.html`, `calculators.js` (the tabs and forms, from the manifest) and `calculators.css` |
| `run.jl`, `run.mjs` | the probes: compile each module, run its entries in Node and compare them with native Julia |

```bash
julia --project=wasm -e 'using Pkg; Pkg.instantiate()'
julia --project=wasm wasm/run.jl                 # the probes of all the sections, or name some: bitterness
julia --project=wasm wasm/build.jl [DIR [DOCS]]  # the page into DIR (wasm/dist), linking to the docs at DOCS (dev)
python3 -m http.server -d wasm/dist              # to see it at http://localhost:8000
```

Julia 1.12 or 1.13 (as WasmTarget) and Node 22 or later are needed. The first compilation of a
run takes about a minute and a half (WasmTarget compiling itself); each module then takes a
few seconds.

The probes call every entry at the defaults and at the points at a quarter, half and three
quarters of the ranges of the inputs, and fail if a result is not identical to native Julia
(an entry that throws must throw in both). They write the modules, and the full text of a
rejection by the compiler, to `wasm/build/`. No `.wasm` file is committed.

The workflow "Publish WASM demo" (`.github/workflows/calculators.yml`) runs the probes on pull
requests that change the formulas or the calculators, and publishes the page on each release
tag and when run by hand from `main`. See "Calculators" in `CONTRIBUTING.md`.
