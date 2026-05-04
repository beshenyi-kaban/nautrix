--  ---------------------------------------------------------------------------
--  Nautrix : shipboard Combat Management System core library.
--
--  This is the root package.  It exports nothing but version metadata and
--  the project-wide exception hierarchy.  All real work lives in the
--  Nautrix.* child packages.
--  ---------------------------------------------------------------------------

package Nautrix is
   pragma Pure;

   Version_Major : constant := 0;
   Version_Minor : constant := 9;
   Version_Patch : constant := 3;

   --  Raised on malformed sensor reports, schema/spec violations, etc.
   Protocol_Error : exception;

   --  Raised when a tactical state invariant is violated (e.g. a track
   --  ID collision, missing reference frame, negative covariance).
   Invariant_Error : exception;

   --  Raised when a configured operational limit is exceeded
   --  (max tracks, max weapons-on-rail, etc.).
   Capacity_Error : exception;

end Nautrix;
