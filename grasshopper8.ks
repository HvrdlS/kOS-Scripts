lock altit to alt:radar - 15.49097.
set talt to 372.
lock steering to heading(0,90).
lock geopos to ship:geoposition.
set landpos to ship:geoposition.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
lock maxDecel to (ship:availablethrust / ship:mass) - g.	
lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
lock idealThrottle to stopDist / altit.		
lock impactTime to altit / abs(ship:verticalspeed).	
until false {
 print "Initializing Hardware...".
 wait 2.
 print "Welcome To Grasshopper OS 6.0".
 wait 0.5.
 print "Press 0 for:GO For Launch!".
 wait until ag10.
 set rm to 2.
 if rm = 2 {
    lock throttle to 1.04 * twr.
    print "Blastoff!".
    lock impactpos to addons:tr:impactpos.
    set targetpos to landpos.
    lock idealVec to targetpos:position - impactpos:position.
    wait until ship:verticalspeed > 10.
    lock throttle to 0.995 * twr.
    lock steering to heading(0,90).

    wait until altit > talt - 25.
    lock throttle to 0.8 * twr.
    
    wait until ship:verticalspeed < 1.51.
    lock throttle to 0.995 * twr.

    wait until altit > talt - 4.5.
    lock throttle to 0.95 * twr.

    wait until ship:verticalspeed < 1.01.
    lock throttle to 0.995 * twr.
 
    wait until altit > talt - 0.5.
    lock throttle to 0.9 * twr.

    wait until ship:verticalspeed < 0.001.
    set rm to 3.
  }

  if rm = 3 {
    lock throttle to 0.995 * twr.
    print altit.
    print idealVec.
    wait 5.
    set rm to 4.
  }

  if rm = 4 {
    lock throttle to 0.9 * twr.
    lock steering to heading(0, 90).

    wait until ship:verticalspeed < -6.
    lock throttle to 0.995 * twr.
    
    wait until altit < 320.
    set rm to 5.
  }

  if rm = 5 {
    wait until altit < 320.
    lock throttle to 1.1 * twr.
    lock steering to .

    wait until ship:verticalspeed > -5.
    lock throttle to 0.995 * twr.

    wait until altit < stopDist.
    lock throttle to idealThrottle.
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