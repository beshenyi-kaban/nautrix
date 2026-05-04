with Ada.Calendar;

package Nautrix.Types is

   --  All angular quantities are radians unless suffixed _Deg.
   subtype Real is Long_Float;

   type Vec3 is array (1 .. 3) of Real;
   type Vec6 is array (1 .. 6) of Real;
   type Mat3 is array (1 .. 3, 1 .. 3) of Real;
   type Mat6 is array (1 .. 6, 1 .. 6) of Real;

   --  6x3 / 3x6 cross-shaped matrices used by the CV Kalman filter.
   type Mat6x3 is array (1 .. 6, 1 .. 3) of Real;
   type Mat3x6 is array (1 .. 3, 1 .. 6) of Real;

   type Geodetic is record
      Lat_Rad : Real;   --  WGS-84 geodetic latitude
      Lon_Rad : Real;   --  WGS-84 longitude
      Alt_M   : Real;   --  metres above the ellipsoid
   end record;

   type ECEF is record
      X, Y, Z : Real;   --  metres in WGS-84 ECEF
   end record;

   type ENU is record
      E, N, U : Real;   --  metres in tangent-plane frame
   end record;

   --  Track kinematic state in the local ENU frame:
   --     (E, N, U, dE/dt, dN/dt, dU/dt).
   subtype Kinematic_State is Vec6;
   subtype Covariance      is Mat6;

   --  Monotonic 32-bit track identifier.  Zero is reserved for "unassigned".
   type Track_Id is mod 2**32;
   No_Track : constant Track_Id := 0;

   type Sensor_Kind is (Radar_2D, ESM_Bearing, AIS, Test_Source);

   type Track_Quality is (Tentative, Confirmed, Coast, Dropped);

   type Affiliation is (Pending, Friend, Neutral, Hostile, Suspect, Unknown);

   --  TAI seconds since 1958-01-01.  We use Long_Float for sub-millisecond
   --  resolution out to centuries.
   type TAI_Time is new Long_Float;

   function Now return TAI_Time;
   --  Wall-clock TAI obtained from Ada.Calendar.

   --  Identity / zero matrices.
   function Zero_Vec6 return Vec6;
   function Zero_Mat6 return Mat6;
   function Identity_Mat6 return Mat6;

end Nautrix.Types;
