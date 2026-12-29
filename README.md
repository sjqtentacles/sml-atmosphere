# sml-atmosphere

[![CI](https://github.com/sjqtentacles/sml-atmosphere/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-atmosphere/actions/workflows/ci.yml)

Zero-dependency Standard ML library implementing the **US Standard Atmosphere 1976** (USSA1976) model, with geopotential/geometric altitude conversions, speed of sound, and exact pressure-altitude inversion.

## API

```sml
signature ATMOSPHERE =
sig
  type state = { tempK : real, pressurePa : real, densityKgM3 : real }

  val atUSSA1976      : real -> state   (* geopotential alt m, -5000..86000 *)
  val speedOfSound    : real -> real    (* temp K -> m/s *)
  val pressureAltitude: real -> real    (* Pa -> geopotential alt m *)
  val geopotentialOf  : real -> real    (* geometric m -> geopotential m *)
  val geometricOf     : real -> real    (* geopotential m -> geometric m *)
end
```

## Usage example

```sml
val state = Atmosphere.atUSSA1976 0.0
(* => { tempK = 288.15, pressurePa = 101325.0, densityKgM3 = 1.225 } *)

val sos = Atmosphere.speedOfSound 288.15
(* => ~340.3 m/s *)

val alt = Atmosphere.pressureAltitude 22000.0
(* => ~11179.6 m *)
```

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
prints sea-level and tropopause atmospheric states, the speed of sound at
288.15 K, the pressure altitude for 22000 Pa, and a
geopotential/geometric altitude round trip (output is byte-identical
under MLton and Poly/ML):

```
Sea level (h = 0.000 m):
  tempK       = 288.150
  pressurePa  = 101325.000
  densityKgM3 = 1.225
Tropopause (h = 11000.000 m):
  tempK       = 216.650
  pressurePa  = 22632.064
  densityKgM3 = 0.364

Speed of sound at 288.15 K = 340.294 m/s

Pressure altitude for 22000 Pa = 11179.628 m

Geopotential/geometric round trip from 10000.0 m geometric:
  geopotential = 9984.293 m
  geometric    = 10000.000 m (round trip)
```

## Scope and limitations

- Valid geopotential altitude range: **-5 000 to 86 000 m** (raises `Fail`
  outside).
- Implements all 7 USSA1976 layers with isothermal and gradient sub-layers.
  They end at 84 852 m (86 km *geometric*); from there to 86 000 m the
  temperature stays at 186.946 K.
- `pressureAltitude` is the closed-form inverse, layer by layer; it raises `Fail`
  for pressures outside the model (about 0.3027 Pa to 177 687 Pa).
- Earth radius constant: 6 356 766 m (as per USSA1976).
- No humidity, wind, or non-standard day corrections.

## Build and test

```
make all-tests   # MLton + Poly/ML
make test        # MLton only
make test-poly   # Poly/ML only
```
