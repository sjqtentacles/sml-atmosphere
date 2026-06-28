signature ATMOSPHERE =
sig
  type state = { tempK : real, pressurePa : real, densityKgM3 : real }

  (* US Standard Atmosphere 1976 state at geopotential altitude (meters, 0..86000 m) *)
  val atUSSA1976 : real -> state

  (* Speed of sound in dry air at given temperature (K), m/s *)
  val speedOfSound : real -> real

  (* Pressure altitude: find geopotential altitude for given pressure in Pa.
     Returns altitude in meters. Uses bisection. *)
  val pressureAltitude : real -> real

  (* Convert geometric altitude (m) to geopotential altitude (m) *)
  val geopotentialOf : real -> real

  (* Convert geopotential altitude (m) to geometric altitude (m) *)
  val geometricOf : real -> real
end
