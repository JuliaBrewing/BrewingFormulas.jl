# The calculators of the documentation

The formulas of BrewingFormulas compiled to WebAssembly with
[WasmTarget.jl](https://github.com/GroupTherapyOrg/WasmTarget.jl), for the calculators of the
documentation pages, which run them in the reader's browser. This folder is its own
environment, not a dependency of the package.

| File | What |
|:-----|:-----|
| `calculators.jl` | the table of the calculators: one row per calculator, with its inputs, outputs and models |
| `generate.jl` | what is generated from the table: the entries, the modules (one per section), the probe points and the manifest |
| `build.jl` | builds the modules and the manifest, for the documentation |
| `run.jl`, `run.mjs` | the probes: compile each module, run its entries in Node and compare them with native Julia |

```bash
julia --project=wasm -e 'using Pkg; Pkg.instantiate()'
julia --project=wasm wasm/run.jl                 # the probes of all the sections, or name some: bitterness
julia --project=wasm wasm/build.jl DIR           # the modules and calculators.json into DIR
```

Julia 1.12 or 1.13 (as WasmTarget) and Node 22 or later are needed. The first compilation of a
run takes about a minute and a half (WasmTarget compiling itself); each module then takes a
few seconds.

The probes call every entry at the defaults and at the points at a quarter, half and three
quarters of the ranges of the inputs, and fail if a result is not identical to native Julia
(an entry that throws must throw in both). They write the modules, and the full text of a
rejection by the compiler, to `wasm/build/`. CI runs them (`.github/workflows/wasm.yml`), and
`docs/make.jl` runs `build.jl` into `docs/src/assets/calculators/`. No `.wasm` file is
committed.

See "Calculators" in `CONTRIBUTING.md` to add a calculator.
