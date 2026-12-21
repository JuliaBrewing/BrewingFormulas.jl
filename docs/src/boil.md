```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Boil and volumes

The density of water as a function of temperature, used for the thermal contraction of wort, and the evaporation in the boil.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package.

```@docs
water_density
```

```@raw html
<div data-calculator="water_density"></div>
```

```@docs
volume_at_temperature
```

```@raw html
<div data-calculator="volume_at_temperature"></div>
```

```@docs
evaporated_volume
```

```@raw html
<div data-calculator="evaporation_rate"></div>
<div data-calculator="evaporation_fraction"></div>
```
