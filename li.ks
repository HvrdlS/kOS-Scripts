//Settings
clearscreen.
set rm to 1.
set preset to "Land In One Piece".
lock alt to ship:altitude - 23.4.
set landingZone to vessel("Land In One Piece"):geoposition.
set entryburnalt to 35000.
lock lngoff to (landingZone:LNG - addons:tr:impactpos:LNG)*10472.
lock latoff to (landingZone:LAT - addons:tr:impactpos:LAT)*10472.
lock myvel to ship:velocity:surface:mag.
lock g to constant:g * body:mass / body:radius^2.
lock maxDecel to (ship:availablethrust / ship:mass) - g.	
lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
lock idealThrottle to stopDist / alt.		
lock impactTime to alt / abs(ship:verticalspeed).
set errorScaling to 1.
sas off.
rcs on.
// Boostback
if rm = 1 {
  print "Welcome to Falcon 9 Landing Software V4".
  print "Your preset is " +  preset.
  toggle ag7. //Turn off all engines, but left the center
  toggle ag6. //Turn on two aditional engines
  lock steering to heading(-landingZone:heading, 179).
  wait 7.
  lock throttle to 1.
  print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.

  until latoff < 6000 {
    clearscreen.
    if lngoff < -20 {  
      lock steering to heading(-landingZone:heading-6, 179).
    }

    if lngoff > 20 {
      lock steering to heading(-landingZone:heading+6, 179).
    } 

    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
  }

  toggle ag6.
  until latoff < 2300 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    if lngoff < -20 {  
      lock steering to heading(-landingZone:heading-6, 179).
    }

    if lngoff > 20 {
      lock steering to heading(-landingZone:heading+6, 179).
    }
  }

  lock throttle to 0.
  wait 2.
  toggle brakes.
  unlock steering.
  unlock throttle.
  print "Bb completed!".
  set rm to 2.
}
//Ascent to Apoapsis and orient for entry burn
if rm = 2 {
  lock steering to heading(90, 90).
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
  until alt < entryburnalt + 7000 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  set ship:control:fore to 1.
  wait 4.
  set ship:control:fore to 0.

  until alt < entryburnalt + 50 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  set targetspeedonentry to ship:velocity:surface:mag - 220.
  lock throttle to 1.
  wait 2.
  toggle ag6.

  until myvel < targetspeedonentry {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock throttle to 0.
  lock aoa to 55.
  lock steering to getSteering().

  until alt < 5000 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock aoa to 45.
  lock steering to getSteering().

  until alt < 3500 {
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
  until alt < stopDist {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock throttle to idealThrottle.
  lock aoa to -4.
  lock steering to getSteering().
    
  until alt < 150 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock aoa to -3.
  lock steering to getSteering().
  toggle gear.
  set rm to 5.
  wait 0.
}

wait 0.
if rm = 5 {
  wait 0.
  until alt < 30 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }
  
  lock steering to up.

  until ship:verticalspeed > -1 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock throttle to 0.03.
  print "My Mum Wonders About Me, stage 1 landing confirmed.".
  print "Lngoff(M): " + lngoff.
  print "Latoff(M): " + latoff.
  wait 0.01.
  set lngoff to 0.
  set latoff to 0.
  wait 1.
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