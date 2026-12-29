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

    fun failsWith name f =
      check name ((ignore (f ()); false) handle Fail _ => true)
    fun pAt h = #pressurePa (Atmosphere.atUSSA1976 h)
    val nan = Math.sqrt ~1.0
    val top = Atmosphere.geopotentialOf 86000.0

    val () = section "altitude range"
    val () = failsWith "200 km raises Fail" (fn () => Atmosphere.atUSSA1976 200000.0)
    val () = failsWith "just above 86000 m raises Fail"
               (fn () => Atmosphere.atUSSA1976 86000.01)
    val () = failsWith "below -5000 m raises Fail"
               (fn () => Atmosphere.atUSSA1976 ~5000.01)
    val () = failsWith "NaN altitude raises Fail" (fn () => Atmosphere.atUSSA1976 nan)
    val () = close "documented top 86000 m is accepted and isothermal"
               (186.946, (#tempK (Atmosphere.atUSSA1976 86000.0)
                          handle Fail _ => 0.0), 1.0E~6)
    val () = close "pressure is continuous at 84852 m"
               (1.0, pAt 84852.0 / pAt 84851.999, 1.0E~6)
    val () = check "pressure still falls above 84852 m"
               ((pAt 86000.0 < pAt 85000.0 andalso pAt 85000.0 < pAt 84852.0)
                handle Fail _ => false)
    val () = close "86 km geometric is 84852.05 m" (84852.05, top, 0.01)
    val () = close "top T" (186.946, #tempK (Atmosphere.atUSSA1976 top), 0.001)
    val () = close "-5000 m T" (320.65, #tempK (Atmosphere.atUSSA1976 ~5000.0), 1.0E~6)

    val () = section "pressure altitude: exact inverse and range"
    val () = close "101325 Pa is 0 m" (0.0, Atmosphere.pressureAltitude 101325.0, 1.0E~6)
    val () = close "22000 Pa" (11179.6, Atmosphere.pressureAltitude 22000.0, 0.05)
    val () = close "110000 Pa is below sea level"
               (~698.3, Atmosphere.pressureAltitude 110000.0, 0.1)
    val () = List.app
               (fn h => close ("inverse at " ^ Real.fmt (StringCvt.FIX (SOME 0)) h ^ " m")
                          (h, Atmosphere.pressureAltitude (pAt h), 1.0E~4))
               [~5000.0, ~1000.0, 5000.0, 11000.0, 15000.0, 20000.0, 25000.0,
                32000.0, 40000.0, 47000.0, 49000.0, 51000.0, 60000.0, 71000.0,
                80000.0, top, 86000.0]
    val () = check "result at the ends stays in atUSSA1976's range"
               ((ignore (pAt (Atmosphere.pressureAltitude (pAt 86000.0)));
                 ignore (pAt (Atmosphere.pressureAltitude (pAt ~5000.0))); true)
                handle Fail _ => false)
    val () = failsWith "pressure above the range raises Fail"
               (fn () => Atmosphere.pressureAltitude 200000.0)
    val () = failsWith "pressure below the range raises Fail"
               (fn () => Atmosphere.pressureAltitude 0.3)
    val () = failsWith "zero pressure raises Fail"
               (fn () => Atmosphere.pressureAltitude 0.0)
    val () = failsWith "negative pressure raises Fail"
               (fn () => Atmosphere.pressureAltitude ~1.0)
    val () = failsWith "NaN pressure raises Fail"
               (fn () => Atmosphere.pressureAltitude nan)

  in Harness.run () end
end
