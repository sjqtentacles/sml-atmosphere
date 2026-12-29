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
    (71000.0, 214.65, ~0.002),
    (84852.0, 186.946, 0.0)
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

  (* The published tables start at -5 km. The seven gradient/isothermal layers
     end at 84852 m (86 km geometric); the standard is isothermal from there to
     91 km geometric, which the last entry of layerData covers. *)
  val minAlt = ~5000.0
  val maxAlt = 86000.0

  (* Last layer (with its base pressure) whose successor does not satisfy
     `reached`; the first layer when none does. *)
  fun pickLayer reached =
    let
      fun go (cur, []) = cur
        | go (cur, next :: rest) = if reached next then go (next, rest) else cur
      val layers = ListPair.zip (layerData, basePa)
    in go (List.hd layers, List.tl layers) end

  fun stateAt h =
    let
      val ((h0, t0, lr), p0) = pickLayer (fn ((h1, _, _), _) => h >= h1)
      val dh = h - h0
      val tempK = t0 + lr * dh
      val pressurePa =
        if Real.abs lr < 1.0E~12
        then p0 * Math.exp (~g0 * M * dh / (Rstar * t0))
        else p0 * Math.pow (tempK / t0, ~(g0 * M) / (Rstar * lr))
      val densityKgM3 = pressurePa * M / (Rstar * tempK)
    in {tempK = tempK, pressurePa = pressurePa, densityKgM3 = densityKgM3} end

  (* Written so that NaN fails the test. *)
  fun atUSSA1976 h =
    if h >= minAlt andalso h <= maxAlt then stateAt h
    else raise Fail "altitude out of range"

  fun speedOfSound tK = Math.sqrt (gamma * (Rstar / M) * tK)

  val maxPa = #pressurePa (stateAt minAlt)
  val minPa = #pressurePa (stateAt maxAlt)

  (* Inverse of the barometric formula in the layer holding pPa. *)
  fun pressureAltitude pPa =
    if pPa >= minPa andalso pPa <= maxPa then
      let
        val ((h0, t0, lr), p0) = pickLayer (fn (_, p1) => pPa <= p1)
        val h =
          if Real.abs lr < 1.0E~12
          then h0 + Rstar * t0 / (g0 * M) * Math.ln (p0 / pPa)
          else h0 + t0 / lr * (Math.pow (pPa / p0, ~(Rstar * lr) / (g0 * M)) - 1.0)
      in
        (* rounding must not push the result outside atUSSA1976's domain *)
        if h < minAlt then minAlt else if h > maxAlt then maxAlt else h
      end
    else raise Fail "pressure out of range"
end
