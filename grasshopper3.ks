lock altit to ship:altitude - 108.
set talt to 120.5 - 108.
lock g to constant:g * body:mass / body:radius^2.	
lock twr to ship:mass * g / ship:availablethrust.
until false {
 print "Initializing Hardware...".
 wait 2.
 print "Welcome To Grasshopper OS 3.0".
 wait 0.5.
 print "Press 0 for:GO For Launch!".
 wait until ag10.
 set rm to 1.
    if rm = 1 {
     lock steering to heading(90,90).
     lock throttle to 1.04 * twr.
     print "Blastoff!".
     wait until ship:verticalspeed > 1.5.
     lock throttle to 0.995 * twr.

     wait until altit > talt - 4.5.
     lock throttle to 0.95 * twr.

     wait until ship:verticalspeed < 1.
     lock throttle to 0.995 * twr.
 
     wait until altit > talt - 0.5.
     lock throttle to 0.9 * twr.
     set rm to 2.
    }

    if rm = 2 {
     wait until ship:verticalspeed < 0.001.
     lock throttle to 0.995 * twr.
     print altit.
     wait 8.
     print rm.

     wait until ship:verticalspeed < 0.2 or ship:verticalspeed < -0.2.
     lock throttle to 0.9 * twr.
     set rm to 3.
    }

    if rm = 3 {
      wait until ship:verticalspeed < -2.
      lock throttle to 0.995 * twr.
      set rm to 4.
    }

    if rm = 4 {
      when altit < 5 then {
         lock throttle to 1.1 * twr.
         wait 1.1.
         lock throttle to 0.995 * twr.
         when ship:status = "Landed" then {
             lock throttle to 0.4.
             wait 1.
             lock throttle to 0.
             print "We landed!".
             wait 0.5.
             unlock throttle.
             unlock steering.
            } 
        }   
    }
}