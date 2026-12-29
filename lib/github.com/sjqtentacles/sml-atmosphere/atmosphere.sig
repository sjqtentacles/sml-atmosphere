signature ATMOSPHERE =
sig
  type state = { tempK : real, pressurePa : real, densityKgM3 : real }

  (* US Standard Atmosphere 1976 state at geopotential altitude (meters).
     The seven-layer model covers -5000 to 84852.05 m; the upper end is 86 km
     geometric (geopotentialOf 86000.0). Raises Fail outside that range and
     for NaN. *)
  val atUSSA1976 : real -> state

  (* Speed of sound in dry air at given temperature (K), m/s *)
  val speedOfSound : real -> real

  (* Pressure altitude: find geopotential altitude for given pressure in Pa.
     Returns altitude in meters: the exact inverse of the pressure given by
     atUSSA1976. Raises Fail for a pressure outside the model's range (about
     0.3734 Pa to 177687 Pa) and for NaN. *)
  val pressureAltitude : real -> real

  (* Convert geometric altitude (m) to geopotential altitude (m) *)
  val geopotentialOf : real -> real

  (* Convert geopotential altitude (m) to geometric altitude (m) *)
  val geometricOf : real -> real
end
