//Settings
clearscreen.
set preset to "Land In One Piece".
lock altit to ship:altitude - 23.3.
set landingZone to vessel("Land In One Piece"):geoposition.
set entryburnalt to 35000.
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
  lock steering to heading(landingZone:heading, 177).
  wait 10.
  lock throttle to 1.
  print "Stage 1 Boostback burn has started.".
  wait 1.

  until latoff > 2000 {
    clearscreen.
    if lngoff > 20 {
      lock steering to heading(landingZone:heading+15, 177).
    } 

    if lngoff < -20 {  
      lock steering to heading(landingZone:heading-15, 177).
    }

    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
    wait 0.01.
  }

  toggle ag6.
  until latoff > -3000 {
     clearscreen.
    if lngoff > 20 {
      lock steering to heading(landingZone:heading+15, 177).
    } 

    if lngoff < -20 {  
      lock steering to heading(landingZone:heading-15, 177).
    }

    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
    wait 0.01.
  }

  lock throttle to 0.
  wait 2.
  toggle brakes.

  wait until throttle = 0.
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
  wait until ship:verticalspeed < -0.
  print "Stage 1 is in apoapsis.".

  until ship:verticalspeed < -250 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  lock steering to srfretrograde.
  set rm to 3.
}

//Entry burn performing
if rm = 3 {
  until altit < entryburnalt + 7000 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  set ship:control:fore to 1.
  wait 4.
  set ship:control:fore to 0.

  until altit < entryburnalt + 50 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  set targetspeedonentry to ship:velocity:surface:mag - 250.
  lock throttle to 1.
  print "Stage 1 Entry Burn has started.".
  wait 2.
  toggle ag6.

  until myvel < targetspeedonentry {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  toggle ag6.
  wait 2.
  lock throttle to 0.
  wait 0.1.
  toggle ag6.
  print "Stage 1 Entry Burn shutdown.".
  lock aoa to 45.
  lock steering to getSteering().
  
  until ship:velocity:surface:mag < 220 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  print "Stage 1 is transonic.".

  until altit < 5000 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  lock aoa to 35.
  lock steering to getSteering().

  until altit < 3500 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  set rm to 4.
}

//Hoverslam
wait 0.
if rm = 4 {
  wait 0.
  until altit < stopDist-400 or altit<1000 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  lock throttle to idealThrottle.
  print "Stage 1 Landing Burn has started.".
  lock aoa to -10.
  lock steering to getSteering().
    
  until altit < 150 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  toggle gear.
  print "Stage 1 Landing legs deployed.".
  lock aoa to -3.

  until altit < 15 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  ]

  lock steering to heading(90,90).
  set rm to 5.
  wait 0.
}

wait 0.
if rm = 5 {
  wait 0.
  until ship:verticalspeed > -0.4 {
     clearscreen.
     print "Lngoff: " + lngoff + " M".
     print "Latoff: " + latoff + " M".
     wait 0.01.
  }

  lock throttle to 0.01.
  print "Land In One Piece, stage 1 landing confirmed.".
  print "Lngoff: " + lngoff + " M".
  print "Latoff: " + latoff + " M".
  wait 0.01.
  set lngoff to 0.
  set latoff to 0.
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