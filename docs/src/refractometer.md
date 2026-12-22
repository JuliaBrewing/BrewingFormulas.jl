```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Refractometer

Refractometers are calibrated for sucrose solutions; wort reads higher by the wort correction factor, and once fermentation starts the alcohol distorts the reading, so the final gravity is estimated by an empirical fit.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#refractometer), which run them, compiled to WebAssembly, in the browser.

```@docs
refractometer_gravity
refractometer_final_gravity
```
