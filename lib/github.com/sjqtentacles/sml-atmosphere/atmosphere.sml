structure Atmosphere :> ATMOSPHERE =
struct
  type state = { tempK : real, pressurePa : real, densityKgM3 : real }

  val g0     = 9.80665
  val Rstar  = 8.31432
  val M      = 0.0289644
  val gamma  = 1.4
  val earthR = 6356766.0

  fun geopotentialOf z = earthR * z / (earthR + z)
  fun geometricOf h    = earthR * h / (earthR - h)

  (* layer: (base geopotential alt m, base temp K, lapse rate K/m) *)
  val layerData : (real * real * real) list = [
    (0.0,     288.15, ~0.0065),
    (11000.0, 216.65,  0.0),
    (20000.0, 216.65,  0.001),
    (32000.0, 228.65,  0.0028),
    (47000.0, 270.65,  0.0),
    (51000.0, 270.65, ~0.0028),
    (71000.0, 214.65, ~0.002)
  ]

  (* Barometric formula: pressure at top of layer given base conditions *)
  fun nextP p0 t0 t1 lr dh =
    if Real.abs lr < 1.0E~12
    then p0 * Math.exp (~g0 * M * dh / (Rstar * t0))
    else p0 * Math.pow (t1 / t0, ~(g0 * M) / (Rstar * lr))

  (* Base pressures, one per layer, computed sequentially from sea level *)
  val basePa : real list =
    let
      fun build _ [] acc = List.rev acc
        | build p0 [_] acc = List.rev (p0 :: acc)
        | build p0 ((h0, t0, lr) :: (rest as (h1, t1, _) :: _)) acc =
            let val p1 = nextP p0 t0 t1 lr (h1 - h0)
            in build p1 rest (p0 :: acc) end
    in build 101325.0 layerData [] end

  fun atUSSA1976 h =
    let
      fun pick [] _ = raise Fail "altitude out of range"
        | pick ((h0, t0, lr) :: rest) (bp :: bps) =
            (case rest of
               [] => ((h0, t0, lr), bp)
             | (h1, _, _) :: _ =>
                 if h < h1 then ((h0, t0, lr), bp)
                 else pick rest bps)
        | pick _ _ = raise Fail "altitude out of range"
      val ((h0, t0, lr), p0) = pick layerData basePa
      val dh = h - h0
      val tempK = t0 + lr * dh
      val pressurePa =
        if Real.abs lr < 1.0E~12
        then p0 * Math.exp (~g0 * M * dh / (Rstar * t0))
        else p0 * Math.pow (tempK / t0, ~(g0 * M) / (Rstar * lr))
      val densityKgM3 = pressurePa * M / (Rstar * tempK)
    in {tempK = tempK, pressurePa = pressurePa, densityKgM3 = densityKgM3} end

  fun speedOfSound tK = Math.sqrt (gamma * (Rstar / M) * tK)

  fun pressureAltitude pPa =
    let
      fun f h = #pressurePa (atUSSA1976 h) - pPa
      fun bisect lo hi =
        if hi - lo < 0.5 then (lo + hi) / 2.0
        else let val mid = (lo + hi) / 2.0
             in if f lo * f mid <= 0.0 then bisect lo mid
                else bisect mid hi end
    in bisect 0.0 86000.0 end
end
