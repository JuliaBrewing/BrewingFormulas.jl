```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Attenuation and alcohol

The relations between the original, real and apparent extracts and the alcohol content, after Balling, and the energy content of beer.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package, for the ABV models side by side.

```@docs
apparent_attenuation
real_attenuation
real_extract
```

```@raw html
<div data-calculator="attenuation"></div>
```

```@docs
apparent_extract
```

```@raw html
<div data-calculator="apparent_extract"></div>
```

```@docs
final_gravity
```

```@raw html
<div data-calculator="final_gravity"></div>
```

```@docs
abw
abv
```

```@raw html
<div data-calculator="abv"></div>
```

```@docs
real_extract_from_abw
```

```@raw html
<div data-calculator="real_extract_from_abw"></div>
```

```@docs
calories
```

```@raw html
<div data-calculator="calories"></div>
```

```@docs
BrewingFormulas.ETHANOL_RELATIVE_DENSITY
```
