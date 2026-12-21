```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing, BrewingFormulas)
```

# Water

The chemistry of brewing water: the ions added by salts, alkalinity and hardness, Kolbach's
residual alkalinity, the protons given by acids, and an estimate of the mash pH by a balance
of charges. Concentrations are in mg/L (or ppm); alkalinity, hardness and residual alkalinity
are in mg/L as CaCO₃, one milliequivalent per liter being 50.04 mg/L as CaCO₃.

The calculators on this page run these functions, compiled to WebAssembly, in your browser: the values are those of the package, for the salts and acids side by side.

```@docs
alkalinity
calcium_hardness
magnesium_hardness
```

```@raw html
<div data-calculator="alkalinity"></div>
```

```@docs
milliequivalents
residual_alkalinity
```

```@raw html
<div data-calculator="residual_alkalinity"></div>
```

```@docs
AbstractSalt
Gypsum
CalciumChloride
EpsomSalt
MagnesiumChloride
TableSalt
BakingSoda
Chalk
SlakedLime
ions
```

```@raw html
<div data-calculator="ions"></div>
```

```@docs
AbstractAcid
LacticAcid
PhosphoricAcid
acid_milliequivalents
```

```@raw html
<div data-calculator="acid_milliequivalents"></div>
```

```@docs
BASE_MALT_DI_PH
MALT_BUFFERING
mash_ph
```

```@raw html
<div data-calculator="mash_ph"></div>
```
