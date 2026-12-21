```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Refractometer

Refractometers are calibrated for sucrose solutions; wort reads higher by the wort correction factor, and once fermentation starts the alcohol distorts the reading, so the final gravity is estimated by an empirical fit.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package, for Terrill's two fits side by side.

```@docs
refractometer_gravity
```

```@raw html
<div data-calculator="refractometer_gravity"></div>
```

```@docs
refractometer_final_gravity
```

```@raw html
<div data-calculator="refractometer_final_gravity"></div>
```
