```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Color

Malt color units (MCU), the color of the grains times their mass over the volume of wort, are additive; they are converted to the SRM color of the wort by one of the color models.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package, for the color models side by side.

```@docs
mcu
```

```@raw html
<div data-calculator="mcu"></div>
```

```@docs
srm
```

```@raw html
<div data-calculator="srm"></div>
```

```@docs
wort_color
```

```@raw html
<div data-calculator="wort_color"></div>
```

```@docs
srm_rgb
srm_hex
```

```@raw html
<div data-calculator="srm_rgb"></div>
```
