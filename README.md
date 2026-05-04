# Nautrix

Ada 2012 library for shipboard Combat Management System (CMS) functions.
Targets surface combatant tactical computers; intended as the kinematic and
decision-support core layered under display/HMI and the tactical data-link
front-ends.

## Scope

* Multi-sensor track store with monotonic 32-bit track IDs and protected
  concurrent access.
* Six-state constant-velocity Kalman filter with Joseph-form covariance update
  for numerical stability.
* Track-to-track and measurement-to-track association: 3-DOF Mahalanobis
  gating and Hungarian (Munkres) assignment.
* Sensor adapters: 2-D air-search radar, ESM bearing-only, and AIS Class A
  position reports (ITU-R M.1371-5, partial).
* Threat evaluation: CPA/TCPA, weapon engagement zone, hostility classification.
* Weapon-Target Assignment (WTA) using cost-minimised Hungarian over
  effectiveness × threat × inventory.
* Link-16 J-series encoder (J3.2 air track, J3.5 land point, J7.0 track
  management) — wire format only, terminal interface out of scope.
* Tamper-evident audit log (chained SHA-256, append-only).
* WGS-84 geodetic <-> ECEF <-> local ENU transforms (Bowring 1976 closed form).

## Layout

```
src/
  nautrix.ads                 -- root package, version, exceptions
  nautrix-types.ads/.adb      -- Position, Velocity, Covariance, Track
  nautrix-geodetic.ads/.adb   -- WGS-84, ECEF, ENU, range/bearing
  nautrix-kalman.ads/.adb     -- 6-state CV Kalman (Joseph form)
  nautrix-tracks.ads/.adb     -- protected track store
  nautrix-association.ads/.adb-- gating + Munkres
  nautrix-fusion.ads/.adb     -- sensor fusion orchestrator
  nautrix-sensors.ads/.adb    -- radar / ESM / AIS adapters
  nautrix-threat.ads/.adb     -- CPA/TCPA, threat scoring
  nautrix-weapons.ads/.adb    -- WTA Hungarian
  nautrix-link16.ads/.adb     -- J-series wire encoder
  nautrix-audit.ads/.adb      -- chained audit log
  nautrix-cms.ads/.adb        -- top-level orchestrator
tests/
  test_kalman.adb
  test_fusion.adb
  test_association.adb
```

## Build

```
gprbuild -P nautrix.gpr
```

Requires GNAT FSF 12+ (Ada 2012 with protected types and bounded containers).

## Coordinate conventions

* Geodetic: latitude/longitude in radians, height in metres above ellipsoid.
* ECEF: metres, X through prime meridian at equator.
* ENU: tangent plane at sensor reference, metres.
* Velocities: metres/second in the same frame as the position.
* Time: TAI seconds since 1958-01-01 00:00:00 (no leap seconds in tactical state).

## Status

Pre-deployment. Functional/integration tested against synthetic recordings.
Not yet certified for live-fire engagement chain.
