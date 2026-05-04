with Nautrix.Types; use Nautrix.Types;

package Nautrix.Geodetic is

   --  WGS-84 ellipsoid constants.
   A_M   : constant Real := 6_378_137.0;             --  semi-major axis (m)
   F     : constant Real := 1.0 / 298.257_223_563;   --  flattening
   B_M   : constant Real := A_M * (1.0 - F);         --  semi-minor axis (m)
   E2    : constant Real := F * (2.0 - F);           --  first eccentricity^2
   EP2   : constant Real := E2 / (1.0 - E2);         --  second eccentricity^2

   --  Mean Earth radius used by spherical haversine helpers.  The CMS
   --  display uses this for quick range/bearing on the tactical picture;
   --  fire-control quality math uses the ellipsoidal forms below.
   R_Mean_M : constant Real := 6_371_008.8;

   ---------------------------------------------------------------------------
   --  Direct conversions
   ---------------------------------------------------------------------------

   function To_ECEF (G : Geodetic) return ECEF;
   --  Direct WGS-84 geodetic -> ECEF.

   function To_Geodetic (E : ECEF) return Geodetic;
   --  Closed-form Bowring (1976) iteration-free conversion.  Numerically
   --  ill-conditioned within ~1 m of the geocentre but otherwise stable
   --  globally including the polar regions.

   ---------------------------------------------------------------------------
   --  Local tangent-plane (ENU) anchored at a sensor reference point.
   ---------------------------------------------------------------------------

   type ENU_Frame is private;

   function Make_Frame (Origin : Geodetic) return ENU_Frame;

   function To_ENU (Frame : ENU_Frame; P : Geodetic) return ENU;
   function To_ENU (Frame : ENU_Frame; P : ECEF)     return ENU;

   function To_Geodetic (Frame : ENU_Frame; P : ENU) return Geodetic;

   ---------------------------------------------------------------------------
   --  Spherical helpers (display quality, ~10 ppm error)
   ---------------------------------------------------------------------------

   function Range_M  (A, B : Geodetic) return Real;
   --  Great-circle range in metres (haversine on the mean sphere).

   function Bearing_Rad (From, To : Geodetic) return Real;
   --  Initial bearing, [0, 2*pi), measured clockwise from true north.

private

   type ENU_Frame is record
      Origin     : Geodetic;
      Origin_E   : ECEF;
      Sin_Lat    : Real;
      Cos_Lat    : Real;
      Sin_Lon    : Real;
      Cos_Lon    : Real;
   end record;

end Nautrix.Geodetic;
