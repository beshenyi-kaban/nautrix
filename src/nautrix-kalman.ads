with Nautrix.Types; use Nautrix.Types;

--  Six-state constant-velocity Kalman filter operating in the local ENU
--  frame.  State vector x = [E, N, U, vE, vN, vU]^T.  The covariance
--  update uses the symmetric Joseph form
--
--      P+ = (I - K H) P- (I - K H)^T + K R K^T
--
--  which preserves positive-definiteness even with finite-precision K.

package Nautrix.Kalman is

   type Filter is record
      X    : Kinematic_State;     --  posterior mean
      P    : Covariance;          --  posterior covariance
      Q    : Covariance;          --  process noise
      Last : TAI_Time;
   end record;

   --  Build a filter seeded from a position-only measurement (E,N,U) with
   --  diagonal measurement covariance R_pos and "small" velocity prior.
   function Init
     (Pos        : Vec3;
      R_Pos      : Mat3;
      V_Var      : Real;
      Q_Diag     : Vec6;
      T          : TAI_Time) return Filter;

   --  Predict to time T (CV motion: F = block(I, dt*I; 0, I)).
   procedure Predict (F : in out Filter; T : TAI_Time);

   --  Update with a 3-D position measurement Z and 3x3 covariance R.
   procedure Update_Position
     (F : in out Filter;
      Z : Vec3;
      R : Mat3);

   --  Mahalanobis-squared distance between Z and the predicted measurement.
   --  Used by Nautrix.Association for gating.
   function Mahalanobis_Sq
     (F : Filter;
      Z : Vec3;
      R : Mat3) return Real;

end Nautrix.Kalman;
