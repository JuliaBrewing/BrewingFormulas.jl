```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Color

Malt color units (MCU), the color of the grains times their mass over the volume of wort, are additive; they are converted to the SRM color of the wort by one of the color models.

These formulas can be tried in the [online calculators](https://juliabrewing.github.io/BrewingFormulas.jl/calculators/#color), which run them, compiled to WebAssembly, in the browser.

```@docs
mcu
srm
wort_color
srm_rgb
srm_hex
```
