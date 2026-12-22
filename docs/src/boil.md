```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Boil and volumes

The density of water as a function of temperature, used for the thermal contraction of wort, and the evaporation in the boil.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#boil), which run them, compiled to WebAssembly, in the browser.

```@docs
water_density
volume_at_temperature
evaporated_volume
```
