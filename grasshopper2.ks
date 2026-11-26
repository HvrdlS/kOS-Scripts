lock altit to ship:altitude - 108.
lock g to constant:g * body:mass / body:radius^2.	
lock twr to ship:mass * g / ship:availablethrust.
print "Initializing hardware...".
wait 2.
print "Welcome to Grasshopper OS 2.0!".
wait 0.5.
print "Press 0 for:GO For Launch!".
wait until ag10.
lock steering to heading(90, 90).
lock throttle to 1.02 * twr.
print "Blastoff!".

wait until altit > 1.6.
lock throttle to 0.9 * twr.

wait until ship:verticalspeed < 0.001.
print ship:altitude - 108.
lock throttle to 0.998 * twr.
wait 2.
lock throttle to 0.9 * twr.
wait 1.1.
lock throttle to 0.998 * twr.

wait until ship:status = "Landed".
lock throttle to 0.4.
wait 1.
lock throttle to 0.