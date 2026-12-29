signature ATMOSPHERE =
sig
  type state = { tempK : real, pressurePa : real, densityKgM3 : real }

  (* US Standard Atmosphere 1976 state at geopotential altitude (meters).
     Covers -5000 to 86000 m. The seven layers of the standard end at 84852 m
     (86 km geometric); above that the temperature stays at 186.946 K. Raises
     Fail outside the range and for NaN. *)
  val atUSSA1976 : real -> state

  (* Speed of sound in dry air at given temperature (K), m/s *)
  val speedOfSound : real -> real

  (* Pressure altitude: find geopotential altitude for given pressure in Pa.
     Returns altitude in meters: the exact inverse of the pressure given by
     atUSSA1976. Raises Fail for a pressure outside the model's range (about
     0.3027 Pa to 177687 Pa) and for NaN. *)
  val pressureAltitude : real -> real

  (* Convert geometric altitude (m) to geopotential altitude (m) *)
  val geopotentialOf : real -> real

  (* Convert geopotential altitude (m) to geometric altitude (m) *)
  val geometricOf : real -> real
end
