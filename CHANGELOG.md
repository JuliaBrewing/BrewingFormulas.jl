# Changelog

Notable changes to BrewingFormulas.jl, newest first. The version numbers follow
[Julia's semantic versioning](https://pkgdocs.julialang.org/v1/compatibility/), in which a
breaking change below 1.0 raises the minor version.

## Unreleased

### Added

- `model_name(model)` gives the name of a model as a `String`, to show in an interface or to
  write to a file such as a BeerJSON recipe:

  ```julia
  julia> model_name(Tinseth())
  "Tinseth"

  julia> model_name(DEFAULT_MODELS.color)
  "Morey"
  ```

  Every model has a name, the sugar contents ↔ gravity equivalences `SugarGravity` and
  `SugarGravityQuad` included. There is no fallback: a model defined in another package
  needs its own `model_name` method, like the other methods that make it a model.

## v0.2.0

### Breaking

- Carbonations are now volumes of CO₂, `volsCO2` (alias `volsCO₂`), where they were `vols`.
  `priming_sugar` and `carbonation_pressure` take the carbonation in `volsCO2`, and
  `residual_co2` and `carbonation_level` return it:

  ```julia
  julia> carbonation_pressure(2.5u"volsCO2", 38u"°F")
  11.246172830000003 psi

  julia> residual_co2(20u"°C")
  0.8614871999999993 volsCO₂
  ```

- A carbonation given in plain `vols` is rejected with an `ArgumentError` naming `volsCO2`.
  `vols` now counts volumes of dissolved gas of any kind, so on its own it does not say
  which gas; every formula here is about CO₂.

- UnitfulBrewing 0.2.0 is required, where the units for dissolved gases were split by gas:
  `volsCO2` for carbonation, `volsN2` for nitrogenation and `vols` for gas of any kind. See
  its [release notes](https://github.com/JuliaBrewing/UnitfulBrewing.jl/releases/tag/v0.2.0).

The online calculators are unaffected: their fields still read `vols`, the name brewers use
for the unit.
