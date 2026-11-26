unlock steering.
clearscreen.
set ship:control:starboard to 0.3.
set ship:controL:top to 0.3.
wait 1.
set ship:control:top to 0.
wait 1.
set ship:control:starboard to 0.
set n to 480.
set c to time:seconds + n.
lock t to c - time:seconds.
until t < 0.0001 {
    clearscreen.
    print "Left to payload deploy: " + t + " Seconds".
}

toggle ag4.
wait 0.1.
stage.
wait 200.