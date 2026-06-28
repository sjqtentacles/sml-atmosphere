structure Tests =
struct
  open Harness
  fun close name (e, a, eps) = check name (Real.abs (e - a) <= eps)

  fun run () =
  let
    val () = section "US Standard Atmosphere table points"
    val s0 = Atmosphere.atUSSA1976 0.0
    val () = close "sea level T"   (288.15,   #tempK       s0, 0.01)
    val () = close "sea level p"   (101325.0, #pressurePa  s0, 10.0)
    val () = close "sea level rho" (1.225,    #densityKgM3 s0, 0.002)

    val s11 = Atmosphere.atUSSA1976 11000.0
    val () = close "11km T" (216.65,  #tempK      s11, 0.01)
    val () = close "11km p" (22632.0, #pressurePa s11, 30.0)

    val s20 = Atmosphere.atUSSA1976 20000.0
    val () = close "20km p" (5474.9, #pressurePa s20, 10.0)

    val () = section "speed of sound"
    val () = close "SoS at 288.15K" (340.3, Atmosphere.speedOfSound 288.15, 0.5)

    val () = section "pressure altitude"
    val alt0 = Atmosphere.pressureAltitude 101325.0
    val () = close "pAlt at sea level" (0.0, alt0, 50.0)
    (* 22000 Pa is below tropopause pressure ~22632 Pa, so altitude > 11000 m *)
    val alt22k = Atmosphere.pressureAltitude 22000.0
    val () = check "pAlt at 22000 Pa > 11000 m" (alt22k > 11000.0)

    val () = section "geopotential/geometric conversions"
    val () = close "geopotential(0)" (0.0, Atmosphere.geopotentialOf 0.0, 1.0E~6)
    val z = 10000.0
    val () = close "geometric round-trip"
               (z, Atmosphere.geometricOf (Atmosphere.geopotentialOf z), 0.1)

  in Harness.run () end
end
