(* demo.sml - deterministic worked example for the US Standard Atmosphere
   1976 model: sea-level and tropopause states, speed of sound, pressure-
   altitude inversion via bisection, and a geopotential/geometric altitude
   round trip. Deterministic: no wall-clock, no unseeded randomness. *)

structure A = Atmosphere

(* Real.toString is compiler-dependent in digit count; use a fixed-width
   format and normalize negative zero so output is byte-identical under
   MLton and Poly/ML. *)
fun fmtR x =
  let val x' = if Real.== (x, 0.0) then 0.0 else x
  in Real.fmt (StringCvt.FIX (SOME 3)) x' end

fun printState label h =
  let val s = A.atUSSA1976 h in
    print (label ^ " (h = " ^ fmtR h ^ " m):\n");
    print ("  tempK       = " ^ fmtR (#tempK s) ^ "\n");
    print ("  pressurePa  = " ^ fmtR (#pressurePa s) ^ "\n");
    print ("  densityKgM3 = " ^ fmtR (#densityKgM3 s) ^ "\n")
  end

val () = printState "Sea level" 0.0
val () = printState "Tropopause" 11000.0

val () = print ("\nSpeed of sound at 288.15 K = "
                ^ fmtR (A.speedOfSound 288.15) ^ " m/s\n")

val () = print ("\nPressure altitude for 22000 Pa = "
                ^ fmtR (A.pressureAltitude 22000.0) ^ " m\n")

val () =
  let
    val geop = A.geopotentialOf 10000.0
    val geom = A.geometricOf geop
  in
    print "\nGeopotential/geometric round trip from 10000.0 m geometric:\n";
    print ("  geopotential = " ^ fmtR geop ^ " m\n");
    print ("  geometric    = " ^ fmtR geom ^ " m (round trip)\n")
  end
