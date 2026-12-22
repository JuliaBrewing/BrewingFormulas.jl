```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Bitterness

The utilization of alpha acids in the boil, given by one of the bitterness models, and the resulting bitterness, taking 1 IBU as 1 mg/L of iso-alpha acids. The isomerization below boiling (hop stands, whirlpools) is given by the rate of isomerization relative to boiling.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#bitterness), which run them, compiled to WebAssembly, in the browser.

```@docs
utilization
isomerization_rate
isomerization_factor
alpha_acid_mass
isomerized_alpha_acids
ibu
```
