clearscreen.
until false {
    lock steering to prograde.
    rcs on.
    wait until vang(ship:facing:vector, ship:velocity:orbit)<0.25.
    wait 2.
    set ship:control:starboard to -0.1.
    wait 1.
    set ship:control:starboard to 0.
    set n to 17.
    set c to time:seconds + n.
    lock t to c - time:seconds.
    until t < 0.00001 {
        print "Left to deploy: " + t + " seconds...".
    }
    
    stage.
    wait 5.
    lock throttle to 1.
    wait 1.
    lock throttle to 0.
    wait 49.
    panels on.
    print "Panels Deploy Confirmed".
    break.
}