//Settings
clearscreen.
set preset to "My Mum Wonders About Me".
lock altit to ship:altitude - 23.8.
set landingZone to vessel("My Mum Wonders About Me"):geoposition.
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
  lock steering to heading(180, 3).
  wait 9.
  lock throttle to 1.
  print "Stage 1 Boostback burn has started.".
  wait 1.

  until latoff > -5000 {
    clearscreen.
    set bbang to 177+(((lngoff/latoff)*90)*(lngoff/latoff)).
    lock steering to heading(bbang, 0).
    print "Lngoff: " + lngoff + " M".
    print "Latoff: " + latoff + " M".
    wait 0.2.
  }

  toggle ag6.
  wait until latoff > -2000.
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
  until altit < entryburnalt + 4000 {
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
  set targetspeedonentry to ship:velocity:surface:mag - 367.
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
  lock aoa to 55.
  lock steering to Angle().
  
  until ship:velocity:surface:mag < 250 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  print "Stage 1 is transonic.".
  wait 2.

  until altit < 5000 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock aoa to 25.
  lock steering to Angle().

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
  until altit < stopDist-550 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock throttle to idealThrottle.
  print "Stage 1 Landing Burn has started.".
  lock aoa to -4.
  lock steering to Angle().
  wait 2.
    
  until altit < 80 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }

  lock aoa to -3.
  lock steering to Angle().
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
  until ship:verticalspeed > -1 or altit < 2 {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }
  
  set latoff to latoff.
  set lngoff to lngoff.
  until ship:status = "Landed" {
    clearscreen.
    print "Latoff(M): " + latoff.
    print "Lngoff(M): " + lngoff.
    wait 1.
  }
  print "Lngoff(M): " + lngoff.
  print "Latoff(M): " + latoff.
  lock throttle to 0.01.
  print "Land In One Piece, stage 1 landing confirmed.".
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
 return Impactpoint():lng - landingZone:lng.
}

function latError {
 return Impactpoint():lat - landingZone:lat.
}

function errorVector {
 return Impactpoint():position - landingZone:position.
}

function Angle {
 local errorVector is errorVector().
 local velVector is -ship:velocity:surface.
 local result is velVector + errorVector*errorScaling.

 if vang(result, velVector) > aoa
 {
   set result to velVector:normalized + tan(aoa)*errorVector:normalized.
 }

 return lookdirup(result, facing:topvector).
}

function Impactpoint {
  if addons:tr:hasimpact { return addons:tr:impactpos. }
    return ship:geoposition.
}