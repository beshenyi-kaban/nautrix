with Ada.Calendar.Conversions;
with Interfaces.C;

package body Nautrix.Types is

   --  Seconds between Ada's Time_Of (1901-01-01) epoch and TAI epoch
   --  (1958-01-01).  57 years inclusive of 14 leap years.
   TAI_Epoch_Offset : constant Long_Float := Long_Float (57 * 365 + 14) * 86_400.0;

   function Now return TAI_Time is
      use Ada.Calendar;
      T  : constant Time := Clock;
      Sec : constant Interfaces.C.long :=
        Ada.Calendar.Conversions.To_Unix_Time (T);
   begin
      --  Unix epoch is 1970-01-01.  TAI epoch is 1958-01-01, 12 years (with
      --  3 leap years) earlier.  We add the offset so the returned value is
      --  TAI seconds.  Leap-second corrections are intentionally not applied
      --  here; tactical code uses a continuous time scale.
      return TAI_Time
        (Long_Float (Sec) + Long_Float (12 * 365 + 3) * 86_400.0);
   end Now;

   function Zero_Vec6 return Vec6 is
      R : Vec6;
   begin
      for I in R'Range loop
         R (I) := 0.0;
      end loop;
      return R;
   end Zero_Vec6;

   function Zero_Mat6 return Mat6 is
      R : Mat6;
   begin
      for I in 1 .. 6 loop
         for J in 1 .. 6 loop
            R (I, J) := 0.0;
         end loop;
      end loop;
      return R;
   end Zero_Mat6;

   function Identity_Mat6 return Mat6 is
      R : Mat6 := Zero_Mat6;
   begin
      for I in 1 .. 6 loop
         R (I, I) := 1.0;
      end loop;
      return R;
   end Identity_Mat6;

end Nautrix.Types;
