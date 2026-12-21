```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Gravity and extract

Degrees Plato are the mass percentage of extract in a solution, and the specific gravity is its density relative to water, both at 20 °C. These definitions relate the gravity, the volume and the mass of extract, and give the volume of a wort from its water and dissolved extract.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package, for the two relations between °P and sg side by side.

```@docs
plato
specific_gravity
```

```@raw html
<div data-calculator="sg_to_plato"></div>
<div data-calculator="plato_to_sg"></div>
```

```@docs
extract_mass
```

```@raw html
<div data-calculator="extract_mass"></div>
```

```@docs
gravity_from_extract
```

```@raw html
<div data-calculator="gravity_from_extract"></div>
```

```@docs
volume_for_gravity
```

```@raw html
<div data-calculator="volume_for_gravity"></div>
```

```@docs
solution_gravity
solution_volume
```

```@raw html
<div data-calculator="solution"></div>
```

```@docs
hydrometer_correction
```

```@raw html
<div data-calculator="hydrometer_correction"></div>
```

```@docs
potential_from_yield
```

```@raw html
<div data-calculator="potential_from_yield"></div>
```

```@docs
yield_from_potential
```

```@raw html
<div data-calculator="yield_from_potential"></div>
```

```@docs
potential_extract
```

```@raw html
<div data-calculator="potential_extract"></div>
```

```@docs
BrewingFormulas.SUCROSE_PPG
```
