lock altit to alt:radar - 15.49097.
set talt to 125.5.
lock steering to heading(0,90).
lock geopos to ship:geoposition.
set landpos to latlng(-4.0973,-84.3582).
set targetpos to landpos:lat - 0.002.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
lock maxDecel to (ship:availablethrust / ship:mass) - g.	
lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
lock idealThrottle to stopDist / altit.		
lock impactTime to altit / abs(ship:verticalspeed).	
until false {
 print "Initializing Hardware...".
 wait 2.
 print "Welcome To Grasshopper OS 7.0".
 wait 0.5.
 print "Press 0 for:GO For Launch!".
 wait until ag10.
 print targetpos.
 set rm to 2.
 if rm = 2 {
     lock throttle to 1.04 * twr.
     print "Blastoff!".
     lock steering to heading(0,94).
     lock impact to addons:tr:impactpos.

     wait until ship:groundspeed > 3.
     lock steering to heading(0,90).

     wait until ship:verticalspeed > 6.5.
     lock throttle to 0.995 * twr.

     wait until impact:lat < targetpos + 0.00002.
     lock steering to heading(0,87).

     wait until altit > talt - 45.
     lock steering to heading(0,89).
     lock throttle to 0.9 * twr.
     print impact.

     wait until ship:groundspeed < 0.12.
     lock steering to heading(0,90).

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
     lock steering to heading(0, 87).
     wait until ship:verticalspeed < -3.4.
     lock throttle to 0.995 * twr.

     wait until ship:groundspeed > 2.5.
     lock steering to heading(0,90).

     wait until impact:lat < landpos:lat + 0.00001 and impact:lat > landpos:lat - 0.00001.

     wait until geopos:lat > landpos:lat - 0.0006.
     lock steering to heading(0,96).

     wait until impact:lat > landpos:lat - 0.00001 and impact:lat < landpos:lat + 0.00001.
     lock steering to heading(0,87).
     wait 1.55.
     lock steering to heading(90,88).
     
     wait until impact:lng < landpos:lng + 0.00001 and impact:lng > landpos:lng - 0.00001.
     lock steering to heading(90,90).
     wait 1.
     lock steering to heading(90,93).
     wait 2.8.
     lock steering to heading(0,90).
     set rm to 5.
    } 

 if rm = 5 {  
     wait until altit < stopDist.
     lock throttle to idealThrottle.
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