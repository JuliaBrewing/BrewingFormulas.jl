# Mash: temperatures, infusions, volumes and losses.
#
# The heat balances take the specific heat of the grain relative to that of water,
# `grain_heat = 0.4` by default, and neglect the heat capacity of the vessel. They are the
# equations of J. Palmer, How to Brew, chapter "The Methods of Mashing", whose constant 0.2
# for ratios in qt/lb (0.41 in L/kg) is the relative specific heat of the grain, ≈ 0.4,
# converted to those units.

"""
    GRAIN_HEAT

The specific heat of grain relative to that of water, `0.4`: the default `grain_heat` of the
heat balances of the mash.

# References

- J. Palmer, *How to Brew*, chapter "The Methods of Mashing": the constant 0.2 of the infusion
  equations, for ratios in qt/lb, is 0.41 for ratios in L/kg, <https://howtobrew.com>.
"""
const GRAIN_HEAT = 0.4

"""
    WATER_SPECIFIC_HEAT

The specific heat (isobaric) of liquid water at 20 °C and 1 atm, `4.1841 kJ/(kg K)`. It varies
by less than 1% from 10 °C to 100 °C.

# References

- NIST Chemistry WebBook, SRD 69, "Thermophysical Properties of Fluid Systems", water, from
  the IAPWS-95 formulation: W. Wagner and A. Pruß, *J. Phys. Chem. Ref. Data* 31 (2002)
  387–535, <https://doi.org/10.1063/1.1461829>, <https://webbook.nist.gov/chemistry/fluid/>.
"""
const WATER_SPECIFIC_HEAT = 4.1841u"kJ/(kg*K)"

"""
    EXTRACT_SPECIFIC_HEAT

The heat capacity of dissolved extract per unit mass, `1.887 kJ/(kg K)`: the apparent molar
heat capacity of aqueous sucrose at 25 °C and 0.4969 mol/kg (about 14.5 °P), `646.0 J/(K mol)`,
over its molar mass, `342.30 g/mol`. The heat capacity of a solution is that of its water plus
this per mass of extract; the apparent molar heat capacity of sucrose goes from 642 to
659 J/(K mol) from 0.015 to 4 mol/kg at 25 °C, and maltose, of the same molar mass, is
similar.

# References

- B. R. Brown, S. P. Ziemer, T. L. Niederhauser and E. M. Woolley, "Apparent molar volumes
  and apparent molar heat capacities of aqueous D(+)-cellobiose, D(+)-maltose, and sucrose at
  temperatures from (278.15 to 393.15) K and at the pressure 0.35 MPa", *J. Chem.
  Thermodyn.* 37 (2005) 843–853, <https://doi.org/10.1016/j.jct.2004.12.004>.
"""
const EXTRACT_SPECIFIC_HEAT = 1.887u"kJ/(kg*K)"

"""
    ETHANOL_SPECIFIC_HEAT

The specific heat (isobaric) of liquid ethanol at 25 °C, `2.440 kJ/(kg K)`: `112.4 J/(K mol)`
over its molar mass, `46.068 g/mol`.

# References

- NIST Chemistry WebBook, SRD 69, ethanol, constant pressure heat capacity of liquid, after
  Petrov, Peshekhodov, et al. (1989), <https://webbook.nist.gov/cgi/cbook.cgi?ID=C64175&Mask=2>.
"""
const ETHANOL_SPECIFIC_HEAT = 2.440u"kJ/(kg*K)"

"""
    strike_temperature(target, grain_temperature, water, grain; grain_heat = GRAIN_HEAT)

The temperature of the strike `water` (a volume or mass) to reach the `target` mash
temperature when mixed with a mass `grain` of grain at `grain_temperature`, by the heat
balance `T_w = T + (c_g m_g / m_w) (T - T_g)`.

# References

- J. Palmer, *How to Brew*, chapter "The Methods of Mashing", initial infusion equation
  `T_w = (0.2 / r)(T - T_g) + T`, with the ratio `r` in qt/lb, <https://howtobrew.com>.

```jldoctest
julia> strike_temperature(67u"°C", 20u"°C", 15u"L", 5u"kg")
73.2779481394733 °C
```
"""
function strike_temperature(target::Unitful.Temperature, grain_temperature::Unitful.Temperature,
                            water::Union{Unitful.Volume, Unitful.Mass}, grain::Unitful.Mass;
                            grain_heat::Real = GRAIN_HEAT)
    t, tg = _val(u"°C", target), _val(u"°C", grain_temperature)
    r = float(uconvert(NoUnits, grain / _water_mass(water)))
    return uconvert(unit(target), (t + grain_heat * r * (t - tg)) * u"°C")
end

"""
    infusion_volume(current, target, water, grain; infusion_temperature = 100u"°C", grain_heat = GRAIN_HEAT)

The volume of water at `infusion_temperature` to add to a mash at temperature `current`,
with the given `water` (volume or mass) and mass `grain`, to raise it to `target`:
`V = (T₂ - T₁)(c_g m_g + m_w) / (T_w - T₂)`.

# References

- J. Palmer, *How to Brew*, chapter "The Methods of Mashing", mash infusion equation
  `W_a = (T₂ - T₁)(0.2 G + W_m) / (T_w - T₂)`, <https://howtobrew.com>.
"""
function infusion_volume(current::Unitful.Temperature, target::Unitful.Temperature,
                         water::Union{Unitful.Volume, Unitful.Mass}, grain::Unitful.Mass;
                         infusion_temperature::Unitful.Temperature = 100u"°C",
                         grain_heat::Real = GRAIN_HEAT)
    t1, t2, tw = _val(u"°C", current), _val(u"°C", target), _val(u"°C", infusion_temperature)
    tw > t2 || throw(ArgumentError("the infusion must be hotter than the target temperature"))
    m = (t2 - t1) * (grain_heat * grain + _water_mass(water)) / (tw - t2)
    return uconvert(u"L", m / WATER_DENSITY_20C)
end

"""
    mash_thickness(water, grain)

The ratio of the `water` volume to the `grain` mass, in `L/kg`.
"""
mash_thickness(water::Unitful.Volume, grain::Unitful.Mass) = uconvert(u"L/kg", water / grain)

"""
    mash_volume(water, grain; displacement = 0.67u"L/kg")

The total volume of a mash with the given `water` volume and `grain` mass, the grain
displacing `displacement` per unit mass.

# References

- The default, 0.32 qt/lb (0.67 L/kg), is from "Calculating Water Usage", *Brew Your Own*,
  <https://byo.com/articles/calculating-water-usage/>.
"""
mash_volume(water::Unitful.Volume, grain::Unitful.Mass; displacement = 0.67u"L/kg") =
    uconvert(unit(water), water + grain * displacement)

"""
    grain_absorption(grain; rate = 1.0u"L/kg")

The volume of liquid retained by a mass `grain` of spent grain, at the given absorption
`rate` (usually from 0.8 to 1.25 L/kg).

# References

- About 0.1 gal/lb (0.83 L/kg) is the usual rule of thumb, e.g. in "How To Brew in a Bag",
  American Homebrewers Association,
  <https://www.homebrewersassociation.org/wp-content/uploads/How-To-Brew-in-a-Bag.pdf>;
  brewing software uses from about 0.7 to 1.2 L/kg. The default here, 1.0 L/kg, is in this
  range and should be adjusted to the equipment.
"""
grain_absorption(grain::Unitful.Mass; rate = 1.0u"L/kg") = uconvert(u"L", grain * rate)

"""
    moisture_water(grain, moisture)

The volume of water (at 20 °C) brought by a mass `grain` of fermentable with the given
`moisture` content (a percentage or fraction).
"""
moisture_water(grain::Unitful.Mass, moisture) =
    uconvert(u"L", grain * _fraction(moisture) / WATER_DENSITY_20C)
