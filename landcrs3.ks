//Settings
set entryburnalt to 37500.
lock alt to ship:altitude - 20.
set landingZone to latlng(0.2, -68.00000).
lock azimuth to landingzone:heading.
set targetspeedonentry to 500.
lock myvel to ship:velocity:surface:mag.
lock ap to ship:apoapsis.
set errorScaling to 1.
set STEERINGMANAGER:MAXSTOPPINGTIME to 15.
set STEERINGMANAGER:PITCHPID:KD to 1.
set STEERINGMANAGER:YAWPID:KD to 1.
set lngoff to (landingZone:LNG - ADDONS:TR:IMPACTPOS:LNG)*10472.
set latoff to (landingZone:LAT - ADDONS:TR:IMPACTPOS:LAT)*10472.
sas off.
rcs on.
set rm to 1.
until false {
    //Boostback
    if rm = 1 {
      toggle ag7.
      toggle ag6.
      lock steering to heading(landingZone:heading, 0).
      lock throttle to 1.
      when lngoff > 1 then {
        lock throttle to 0.
        set rm to 2.
      }

      when latoff < -20 then {
        lock steering to heading(landingZone:heading - 2).
        preserve.
      }

      when latoff > 20 then {
        lock steering to heading(landingZone:heading + 2).
        preserve.
      }
    }

    //Ascent to Apoapsis and orient for entry burn
    if rm = 2 {
      lock steering to heading(azimuth, 90).
      wait until alt < 45000.
      lock steering to srfretrograde.
      set rm to 3.
    }

    //Entry burn performing
    if rm = 3 {
        wait until alt < entryburnalt + 2000.
        set ship:control:fore to 1.

        wait until alt < entryburnalt + 50.
        set ship:control:fore to 0.
        lock throttle to 1.
        wait 2.
        toggle ag6.

        wait until myvel < targetspeedonentry.
        lock throttle to 0.
        set aoa to 200.
        lock steering to getSteering().

        wait until alt < 15000.
        set aoa to -200.
        set rm to 4.
    }

    //Hoverslam
    if rm = 4 {
      lock g to constant:g * body:mass / body:radius^2.
      lock maxDecel to (ship:availablethrust / ship:mass) - g.	
      lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
      lock idealThrottle to stopDist / alt.		
      lock impactTime to altit / abs(ship:verticalspeed).
      set aoa to 20.
      wait until alt < stopDist.
      lock steering to getSteering().

      wait until alt < stopDist.
      lock throttle to idealThrottle.

      wait until alt < 500.
      set aoa to 5.
        
      wait until alt < 250.
      set aoa to -5.
        
      wait until alt < 110.
      set aoa to 1.
      toggle ag1.

      wait until alt < 20.
      lock steering to heading(Azimuth, 90).

      wait until ship:status = "Splashed" or "Landed".
      lock throttle to 0.4.
      wait 1.
      lock throttle to 0.
      print "Landing confirmed!".
      print landingZone.
      print ship:geoposition.
      wait 1.
      rcs off.
      sas off.
      unlock throttle.
      unlock steering.
    }

    break.
}

//Functions
function getImpact {
  if addons:tr:hasimpact { return addons:tr:impactpos. }
    return ship:geoposition.
}

function lngError {
  return getImpact():lng - landingZone:lng.
}

function latError {
  return getImpact():lat - landingZone:lat.
}

function errorVector {
  return getImpact():position - landingZone:position.
}

function getSteering {
  local errorVector is errorVector().
  local velVector is -ship:velocity:surface.
  local result is velVector + errorVector*errorScaling.

  if vang(result, velVector) > aoa
  {
    set result to velVector:normalized + tan(aoa)*errorVector:normalized.
  }

  return lookdirup(result, facing:topvector).
}