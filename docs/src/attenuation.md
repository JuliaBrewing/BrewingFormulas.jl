```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Attenuation and alcohol

The relations between the original, real and apparent extracts and the alcohol content, after Balling, and the energy content of beer.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#attenuation), which run them, compiled to WebAssembly, in the browser.

```@docs
apparent_attenuation
real_attenuation
real_extract
apparent_extract
final_gravity
abw
abv
real_extract_from_abw
calories
BrewingFormulas.ETHANOL_RELATIVE_DENSITY
```
