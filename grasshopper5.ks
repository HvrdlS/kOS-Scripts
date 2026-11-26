lock altit to alt:radar - 15.49097.
set talt to 125.
lock steering to heading(90,90).
set targetpos to ship:geoposition.
lock currentpos to ship:geoposition.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
lock maxDecel to (ship:availablethrust / ship:mass) - g.	
lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
lock idealThrottle to stopDist / altit.		
lock impactTime to altit / abs(ship:verticalspeed).	
until false {
 print "Initializing Hardware...".
 wait 2.
 print "Welcome To Grasshopper OS 5.0".
 wait 0.5.
 print "Press 0 for:GO For Launch!".
 wait until ag10.
 set rm to 2.
 if rm = 2 {
    lock throttle to 1.04 * twr.
    print "Blastoff!".
    wait until ship:verticalspeed > 5.
    lock throttle to 0.995 * twr.
    lock steering to heading(90,90).

    wait until altit > talt - 35.
    lock throttle to 0.9 * twr.
    lock steering to r(90,89.5,90).
    wait 0.5.
    lock steering to heading(90,90).

    wait until ship:verticalspeed < 2.01.
    lock throttle to 0.995 * twr.

    wait until altit > talt - 15.5.
    lock throttle to 0.95 * twr.
    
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
    wait 5.
    set rm to 4.
  }

  if rm = 4 {
    lock throttle to 0.9 * twr.
    wait until ship:verticalspeed < -6.
    lock throttle to 0.995 * twr.
    lock steering to r(89.6,89,90).
    wait 0.51.
    lock steering to heading(90,90).
    set rm to 5.
  }

  if rm = 5 {
    wait until altit < stopDist.
    lock throttle to idealThrottle.
    lock steering to heading(90,90).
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