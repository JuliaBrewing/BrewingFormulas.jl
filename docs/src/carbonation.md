```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Carbonation

The CO₂ left in the beer after fermentation, the priming sugar to reach a given carbonation, and the pressure for forced carbonation.

Carbonations are volumes of CO₂, `volsCO2` (or `volsCO₂`), with 1 volsCO2 = 1.977 g/L of dissolved CO₂ (`CarbonationDensity()` in UnitfulBrewing). Plain `vols`, volumes of dissolved gas of any kind, is rejected, since it does not say which gas; before UnitfulBrewing 0.2.0, `vols` was itself the unit of carbonation.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#carbonation), which run them, compiled to WebAssembly, in the browser.

```@docs
residual_co2
priming_sugar
AbstractPrimingSugar
PrimingSugar
Sucrose
Glucose
CornSugar
co2_yield
carbonation_pressure
carbonation_level
```
