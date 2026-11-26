//Settings
clearscreen.
set preset to "LZ-4".
lock altit to alt:radar - 22.5.
set landingZone to latlng(-0.556128,-88.461235).
set entryburnalt to 26000.
lock lngoff to (landingZone:LNG - addons:tr:impactpos:LNG)*10472.
lock latoff to (landingZone:LAT - addons:tr:impactpos:LAT)*10472.
lock myvel to ship:velocity:surface:mag.
lock g to constant:g * body:mass / body:radius^2.
lock maxDecel to (ship:availablethrust / ship:mass) - g.	
lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
lock idealThrottle to stopDist / altit.		
lock impactTime to altit / abs(ship:verticalspeed).
set errorScaling to 1.
sas off.
rcs on.
set rm to 1.
//Boostback
if rm = 1 {
  toggle ag7. //Turn off all engines, but left the center
  toggle ag6. //Turn on two aditional engines
  lock steering to heading(landingZone:heading, 3).
  wait 5.
  lock throttle to 1.
  print "Stage 1 Boostback burn has started.".
  wait 1.

  until latoff < 1000 {
    clearscreen.
    if lngoff > 10 {
      lock steering to heading(landingZone:heading+5, 3).
    } 

    if lngoff < -10 {  
      lock steering to heading(landingZone:heading-9, 3).
    }

    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
    wait 0.2.
  }

  toggle ag6.
  until latoff < -1800 {
    if lngoff > 10 {
      lock steering to heading(landingZone:heading+5, 3).
    } 

    if lngoff < -10 {  
      lock steering to heading(landingZone:heading-5, 3).
    }

    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  lock throttle to 0.
  wait 2.
  toggle brakes.
  unlock steering.
  unlock throttle.
  wait 3.
  print "Bb completed!".
  rcs on.
  set rm to 2.
}
//Ascent to Apoapsis and orient for entry burn
if rm = 2 {
  clearscreen.
  print "Welcome to Falcon 9 Landing Software V5.".
  print "Your preset is " +  preset.
  lock steering to heading(90, 90).
  until ship:verticalspeed < -0 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  print "Stage 1 is in apoapsis.".

  until ship:verticalspeed < -250 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  lock steering to srfretrograde.
  set rm to 3.
}

//Entry burn performing
if rm = 3 {
  until altit < entryburnalt + 3000 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  set ship:control:fore to 1.
  wait 4.
  set ship:control:fore to 0.

  until altit < entryburnalt + 50 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  set targetspeedonentry to ship:velocity:surface:mag - 347.
  lock throttle to 1.
  print "Stage 1 Entry Burn has started.".
  wait 2.
  toggle ag6.

  until myvel < targetspeedonentry {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  toggle ag6.
  wait 2.
  lock throttle to 0.
  wait 0.1.
  toggle ag6.
  print "Stage 1 Entry Burn shutdown.".
  lock aoa to 45.
  lock steering to getSteering().
  
  until ship:velocity:surface:mag < 225 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  print "Stage 1 is transonic.".

  until altit < 3500 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  set rm to 4.
}

//Hoverslam
wait 0.
if rm = 4 {
  wait 0.
  until altit < stopDist-600 or altit < 1000 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  lock throttle to idealThrottle.
  print "Stage 1 Landing Burn has started.".
  lock aoa to -4.
  lock steering to getSteering().
    
  until altit < 120 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  lock aoa to -2.
  lock steering to getSteering().
  toggle gear.
  print "Stage 1 Landing legs have deployed.".
  until altit < 40 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock steering to lookdirup(-ship:velocity:surface,ship:facing:topvector).
  until altit < 10 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock steering to lookdirup(up:vector,ship:facing:topvector).
  wait 1.
  set rm to 5.
  wait 0.
}

wait 0.
if rm = 5 {
  wait 0.
  until ship:verticalspeed > -1 or altit < 0.5 {
    clearscreen.
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
  }

  lock throttle to 0.01.
  print "LZ-4, Stage 1 landing confirmed.".
  print "Lngoff: " + lngoff + " M".
  print "Latoff: " + latoff + " M".
  wait 3.
  lock throttle to 0.
  wait 20.
  unlock steering.
  unlock throttle.
  sas off.
  rcs off.
  toggle brakes.
  set done to true.
}

//Functions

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

function getImpact {
  if addons:tr:hasimpact { return addons:tr:impactpos. }
    return ship:geoposition.
}