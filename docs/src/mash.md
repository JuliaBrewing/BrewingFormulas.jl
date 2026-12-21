```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Mash

Temperatures and volumes of the mash. The heat balances take the specific heat of the grain relative to that of water, `grain_heat = 0.4` by default ([`GRAIN_HEAT`](@ref)), and neglect the heat capacity of the vessel. The specific heats of water, dissolved extract and ethanol are given for heat balances of worts and beers.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package.

```@docs
strike_temperature
```

```@raw html
<div data-calculator="strike_temperature"></div>
```

```@docs
infusion_volume
```

```@raw html
<div data-calculator="infusion_volume"></div>
```

```@docs
mash_thickness
mash_volume
```

```@raw html
<div data-calculator="mash_volume"></div>
```

```@docs
grain_absorption
```

```@raw html
<div data-calculator="grain_absorption"></div>
```

```@docs
moisture_water
```

```@raw html
<div data-calculator="moisture_water"></div>
```

```@docs
GRAIN_HEAT
WATER_SPECIFIC_HEAT
EXTRACT_SPECIFIC_HEAT
ETHANOL_SPECIFIC_HEAT
```
