with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;
use  Ada.Numerics.Long_Elementary_Functions;

package body Nautrix.Geodetic is

   Pi : constant Real := Ada.Numerics.Pi;
   Two_Pi : constant Real := 2.0 * Pi;

   ---------------------------------------------------------------------------
   --  Geodetic <-> ECEF
   ---------------------------------------------------------------------------

   function To_ECEF (G : Geodetic) return ECEF is
      Sl : constant Real := Sin (G.Lat_Rad);
      Cl : constant Real := Cos (G.Lat_Rad);
      So : constant Real := Sin (G.Lon_Rad);
      Co : constant Real := Cos (G.Lon_Rad);
      N  : constant Real := A_M / Sqrt (1.0 - E2 * Sl * Sl);
   begin
      return (X => (N + G.Alt_M) * Cl * Co,
              Y => (N + G.Alt_M) * Cl * So,
              Z => (N * (1.0 - E2) + G.Alt_M) * Sl);
   end To_ECEF;

   function To_Geodetic (E : ECEF) return Geodetic is
      --  Closed-form Bowring 1976.  See "Transformation from spatial to
      --  geographical coordinates", Survey Review XXIII, 181 (1976).
      P     : constant Real := Sqrt (E.X * E.X + E.Y * E.Y);
      Theta : constant Real := Arctan (E.Z * A_M, P * B_M);
      Sin_T : constant Real := Sin (Theta);
      Cos_T : constant Real := Cos (Theta);
      Lat   : Real;
      Lon   : Real;
      N     : Real;
   begin
      Lon := Arctan (E.Y, E.X);

      --  Bowring's auxiliary form gives latitude in one shot.
      Lat := Arctan
        (E.Z + EP2 * B_M * Sin_T * Sin_T * Sin_T,
         P   - E2  * A_M * Cos_T * Cos_T * Cos_T);

      N := A_M / Sqrt (1.0 - E2 * Sin (Lat) * Sin (Lat));

      return (Lat_Rad => Lat,
              Lon_Rad => Lon,
              Alt_M   => P / Cos (Lat) - N);
   end To_Geodetic;

   ---------------------------------------------------------------------------
   --  Local tangent plane
   ---------------------------------------------------------------------------

   function Make_Frame (Origin : Geodetic) return ENU_Frame is
   begin
      return (Origin     => Origin,
              Origin_E   => To_ECEF (Origin),
              Sin_Lat    => Sin (Origin.Lat_Rad),
              Cos_Lat    => Cos (Origin.Lat_Rad),
              Sin_Lon    => Sin (Origin.Lon_Rad),
              Cos_Lon    => Cos (Origin.Lon_Rad));
   end Make_Frame;

   function To_ENU (Frame : ENU_Frame; P : ECEF) return ENU is
      DX : constant Real := P.X - Frame.Origin_E.X;
      DY : constant Real := P.Y - Frame.Origin_E.Y;
      DZ : constant Real := P.Z - Frame.Origin_E.Z;
   begin
      --  Standard rotation: R_enu = [ -sLon         cLon         0 ;
      --                              -sLat cLon  -sLat sLon  cLat ;
      --                               cLat cLon   cLat sLon  sLat ]  * dXYZ
      return (E => -Frame.Sin_Lon * DX  + Frame.Cos_Lon * DY,
              N => -Frame.Sin_Lat * Frame.Cos_Lon * DX
                   - Frame.Sin_Lat * Frame.Sin_Lon * DY
                   + Frame.Cos_Lat * DZ,
              U =>  Frame.Cos_Lat * Frame.Cos_Lon * DX
                   + Frame.Cos_Lat * Frame.Sin_Lon * DY
                   + Frame.Sin_Lat * DZ);
   end To_ENU;

   function To_ENU (Frame : ENU_Frame; P : Geodetic) return ENU is
   begin
      return To_ENU (Frame, To_ECEF (P));
   end To_ENU;

   function To_Geodetic (Frame : ENU_Frame; P : ENU) return Geodetic is
      --  Inverse of the rotation above; transposed because R is orthogonal.
      DX : constant Real :=
        -Frame.Sin_Lon * P.E
        - Frame.Sin_Lat * Frame.Cos_Lon * P.N
        + Frame.Cos_Lat * Frame.Cos_Lon * P.U;
      DY : constant Real :=
         Frame.Cos_Lon * P.E
        - Frame.Sin_Lat * Frame.Sin_Lon * P.N
        + Frame.Cos_Lat * Frame.Sin_Lon * P.U;
      DZ : constant Real :=
         Frame.Cos_Lat * P.N
        + Frame.Sin_Lat * P.U;
   begin
      return To_Geodetic
        ((X => Frame.Origin_E.X + DX,
          Y => Frame.Origin_E.Y + DY,
          Z => Frame.Origin_E.Z + DZ));
   end To_Geodetic;

   ---------------------------------------------------------------------------
   --  Spherical helpers
   ---------------------------------------------------------------------------

   function Range_M (A, B : Geodetic) return Real is
      DLat : constant Real := B.Lat_Rad - A.Lat_Rad;
      DLon : constant Real := B.Lon_Rad - A.Lon_Rad;
      H    : constant Real :=
         Sin (DLat * 0.5) ** 2 +
         Cos (A.Lat_Rad) * Cos (B.Lat_Rad) * Sin (DLon * 0.5) ** 2;
   begin
      return 2.0 * R_Mean_M * Arctan (Sqrt (H), Sqrt (1.0 - H));
   end Range_M;

   function Bearing_Rad (From, To : Geodetic) return Real is
      DLon : constant Real := To.Lon_Rad - From.Lon_Rad;
      Y    : constant Real := Sin (DLon) * Cos (To.Lat_Rad);
      X    : constant Real :=
         Cos (From.Lat_Rad) * Sin (To.Lat_Rad) -
         Sin (From.Lat_Rad) * Cos (To.Lat_Rad) * Cos (DLon);
      B    : Real := Arctan (Y, X);
   begin
      if B < 0.0 then
         B := B + Two_Pi;
      end if;
      return B;
   end Bearing_Rad;

end Nautrix.Geodetic;
