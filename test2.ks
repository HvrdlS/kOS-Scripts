lock altit to alt:radar - 22.53.
set talt to 125.
set landingZone to latlng(-4.09736328285787,-84.3582260902488).
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
lock maxDecel to (ship:availablethrust / ship:mass) - g.	
lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
lock idealThrottle to stopDist / altit.		
lock impactTime to altit / abs(ship:verticalspeed).	
set steeringmanager:yawts to 2.0.
set steeringmanager:pitchts to 2.0.
set steeringmanager:pitchpid:kd to 0.6.
set steeringmanager:maxstoppingtime to 1.
addons:tr:settarget(landingZone).

function getImpact {
  if addons:tr:hasimpact { return addons:tr:impactpos. }
    return ship:geoposition.
}

until false {
 print "Initializing Hardware...".
 wait 2.
 print "Welcome To Grasshopper OS 8.0".
 wait 0.5.
 print "Press 0 for:GO For Launch!".
 wait until ag10.
 lock steering to heading(0,90).
 set rm to 2.
 if rm = 2 {
    lock throttle to 1.
    print "Blastoff!".
    lock steering to landingZone:position.
    wait until ship:verticalspeed > 7.
    lock throttle to 0.994 * twr.

    wait until altit > talt - 25.
    lock steering to up.
    lock throttle to 0.8 * twr.
    
    wait until ship:verticalspeed < 1.51.
    lock throttle to 0.994 * twr.

    wait until altit > talt - 4.5.
    lock throttle to 0.95 * twr.

    wait until ship:verticalspeed < 1.01.
    lock throttle to 0.994 * twr.
 
    wait until altit > talt - 0.5.
    lock throttle to 0.9 * twr.

    wait until ship:verticalspeed < 0.001.
    set rm to 3.
  }

  if rm = 3 {
    lock throttle to 0.994 * twr.
    wait 4.
    set rm to 4.
  }

  if rm = 4 {
    lock throttle to 0.9 * twr.
    lock steering to heading(0, 90).

    wait until ship:verticalspeed < -7.
    lock throttle to 0.995 * twr.
    
    wait until altit < 100.
    set rm to 5.
  }

  if rm = 5 {
    wait until altit < 100.
    lock throttle to 1.

    wait until ship:verticalspeed > -5.
    lock throttle to 0.994 * twr.

    wait until altit < stopDist.
    lock throttle to idealThrottle.

    wait until impactTime < 3.
    lock steering to heading(0,90).
    set rm to 6.
  }

  if rm = 6 {
    wait until ship:status = "Landed".
    lock throttle to 0.4.
    wait 1.
    lock throttle to 0.
    print "We landed!".
    wait 0.5.
    unlock throttle.
    unlock steering.   
  }
  
  break.
}