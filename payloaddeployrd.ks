lock steering to srfprograde.
wait until vang(ship:facing:vector, ship:velocity:surface)<0.25.
wait 5.
unlock steering.
set ship:control:starboard to 1.
set ship:controL:top to 1.
wait 2.
set ship:control:top to 0.
wait 2.
set ship:control:starboard to 0.
set n to 84.
set c to time:seconds + n.
lock t to c - time:seconds.
until t < 0.001 {
    clearscreen.
    print "Left to payload deploy first sat: " + t + " Seconds".
}

stage.
set n to 80.
set c to time:seconds + n.
lock t to c - time:seconds.
until t < 0.001 {
    clearscreen.
    print "Left to payload deploy second sat: " + t + " Seconds".
}

stage.
set n to 80.
set c to time:seconds + n.
lock t to c - time:seconds.
until t < 0.001 {
    clearscreen.
    print "Left to payload deploy third sat: " + t + " Seconds".
}

stage.
wait 100000.