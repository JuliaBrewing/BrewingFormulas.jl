```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Bitterness

The utilization of alpha acids in the boil, given by one of the bitterness models, and the resulting bitterness, taking 1 IBU as 1 mg/L of iso-alpha acids. The isomerization below boiling (hop stands, whirlpools) is given by the rate of isomerization relative to boiling.

The calculators below run these functions, compiled to WebAssembly, in your browser; the
values are those of the package, for the models shown side by side.

```@docs
utilization
```

```@raw html
<div data-calculator="utilization"></div>
```

```@docs
isomerization_rate
isomerization_factor
```

```@raw html
<div data-calculator="isomerization"></div>
```

```@docs
alpha_acid_mass
```

```@raw html
<div data-calculator="alpha_acid_mass"></div>
```

```@docs
isomerized_alpha_acids
ibu
```

```@raw html
<div data-calculator="ibu"></div>
```
