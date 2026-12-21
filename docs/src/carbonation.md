```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Carbonation

The CO₂ left in the beer after fermentation, the priming sugar to reach a given carbonation, and the pressure for forced carbonation.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package, for the priming sugars side by side.

```@docs
residual_co2
```

```@raw html
<div data-calculator="residual_co2"></div>
```

```@docs
priming_sugar
AbstractPrimingSugar
PrimingSugar
Sucrose
Glucose
CornSugar
co2_yield
```

```@raw html
<div data-calculator="priming_sugar"></div>
```

```@docs
carbonation_pressure
```

```@raw html
<div data-calculator="carbonation_pressure"></div>
```

```@docs
carbonation_level
```

```@raw html
<div data-calculator="carbonation_level"></div>
```
