//Settings
clearscreen.
set preset to "BFT".
lock altit to ship:altitude - 23.6.
set landingZone to vessel("Big Floating Thing"):geoposition.
set entryburnalt to 32000.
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
  lock steering to heading(landingZone:heading, 180).
  wait 10.
  lock throttle to 1.
  print "Stage 1 Boostback burn has started.".
  wait 1.

  until lngoff > -9500 {
    clearscreen.
    if latoff > 20 {
      lock steering to heading(landingZone:heading+10, 180).
    } 

    if latoff < -20 {  
      lock steering to heading(landingZone:heading-10, 180).
    }

    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
    wait 0.01.
  }

  toggle ag6.
  lock throttle to 0.5.
  until lngoff > -2900 {
    clearscreen.
    if latoff > 20 {
      lock steering to heading(landingZone:heading+10, 180).
    } 

    if latoff < -20 {  
      lock steering to heading(landingZone:heading-10, 180).
    }
  }
  lock throttle to 0.
  wait 2.
  toggle brakes.
  unlock steering.
  unlock throttle.
  print "Boostback completed!".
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
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  print "Stage 1 is in apoapsis.".

  until ship:verticalspeed < -250 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock steering to srfretrograde.
  set rm to 3.
}

//Entry burn performing
if rm = 3 {
  until altit < entryburnalt + 7000 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  set ship:control:fore to 1.
  wait 4.
  set ship:control:fore to 0.

  until altit < entryburnalt + 50 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  set targetspeedonentry to ship:velocity:surface:mag - 361.
  lock throttle to 1.
  print "Stage 1 Entry Burn has started.".
  wait 2.
  toggle ag6.

  until myvel < targetspeedonentry {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  toggle ag6.
  wait 2.
  lock throttle to 0.
  wait 0.1.
  toggle ag6.
  print "Stage 1 Entry Burn shutdown.".
  lock aoa to 75.
  lock steering to getSteering().
  until altit < 3500 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  set rm to 4.
}

//Hoverslam
wait 0.
if rm = 4 {
  wait 0.
  until altit < stopDist-600 or altit < 1000 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock throttle to idealThrottle.
  print "Stage 1 Landing Burn has started.".
  lock aoa to -4.
  lock steering to getSteering().
  wait 2.
    
  until altit < 80 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock aoa to -3.
  lock steering to getSteering().
  toggle gear.
  print "Stage 1 Landing legs deployed.".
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
  until ship:verticalspeed > -1 or altit < 3 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }
  
  set latoff to latoff.
  set lngoff to lngoff.
  lock throttle to 0.02.
  print "Lngoff(M): " + lngoff.
  print "Latoff(M): " + latoff.
  print preset + ", " + "stage 1 landing confirmed.".
  wait 2.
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