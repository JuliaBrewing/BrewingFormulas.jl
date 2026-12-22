```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Mash

Temperatures and volumes of the mash. The heat balances take the specific heat of the grain relative to that of water, `grain_heat = 0.4` by default ([`GRAIN_HEAT`](@ref)), and neglect the heat capacity of the vessel. The specific heats of water, dissolved extract and ethanol are given for heat balances of worts and beers.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#mash), which run them, compiled to WebAssembly, in the browser.

```@docs
strike_temperature
infusion_volume
mash_thickness
mash_volume
grain_absorption
moisture_water
GRAIN_HEAT
WATER_SPECIFIC_HEAT
EXTRACT_SPECIFIC_HEAT
ETHANOL_SPECIFIC_HEAT
```
