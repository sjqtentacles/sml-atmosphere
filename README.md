# sml-atmosphere

Zero-dependency Standard ML library implementing the **US Standard Atmosphere 1976** (USSA1976) model, with geopotential/geometric altitude conversions, speed of sound, and pressure-altitude inversion via bisection.

## API

```sml
signature ATMOSPHERE =
sig
  type state = { tempK : real, pressurePa : real, densityKgM3 : real }

  val atUSSA1976      : real -> state   (* geopotential alt m, 0..86000 *)
  val speedOfSound    : real -> real    (* temp K -> m/s *)
  val pressureAltitude: real -> real    (* Pa -> geopotential alt m *)
  val geopotentialOf  : real -> real    (* geometric m -> geopotential m *)
  val geometricOf     : real -> real    (* geopotential m -> geometric m *)
end
```

## Example

```sml
val state = Atmosphere.atUSSA1976 0.0
(* => { tempK = 288.15, pressurePa = 101325.0, densityKgM3 = 1.225 } *)

val sos = Atmosphere.speedOfSound 288.15
(* => ~340.3 m/s *)

val alt = Atmosphere.pressureAltitude 22000.0
(* => ~11500 m *)
```

## Scope and limitations

- Valid geopotential altitude range: **0 to 86 000 m** (raises `Fail` outside).
- Implements all 7 USSA1976 layers with isothermal and gradient sub-layers.
- `pressureAltitude` uses bisection with 0.5 m convergence.
- Earth radius constant: 6 356 766 m (as per USSA1976).
- No humidity, wind, or non-standard day corrections.

## Build and test

```
make all-tests   # MLton + Poly/ML
make test        # MLton only
make test-poly   # Poly/ML only
```
