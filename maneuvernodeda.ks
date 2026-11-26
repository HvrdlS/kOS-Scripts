set TargetAp to 170000.
set TargetPe to TargetAp.
set TargetVelocity to (ship:body:mu * (2 / (ship:body:radius + TargetAp) - 1 / ship:orbit:semimajoraxis).
set nodetime to eta:periapsis + time:seconds.
lock time to time:seconds.
set NeedVelocity to velocityat(ship, time):orbit:mag - TargetVelocity.
lock max_acc to 8 / ship:mass.
lock burn_duration to NeedVelocity / max_acc.
set rm to 1.
if rm = 1 {
    wait until time < (nodetime - (burn_duration / 2)) -20.
    lock steering to prograde.
    rcs on.

    wait until time = nodetime - (burn_duration / 2).
    lock throttle to 1.

    wait until ship:apoapsis > TargetAp - 1.
    lock throttle to 0.
    rcs off.
}

set TargetVelocity2 to (ship:body:mu * (2 / (ship:body:radius + TargetPe) - 1 / ship:orbit:semimajoraxis).
set nodetime2 to eta:apoapsis + time:seconds.
set NeedVelocity2 to velocityat(ship, time):orbit:mag - TargetVelocity2.
set rm to 2.
if rm = 2 {
    wait until time < (nodetime2 - (burn_duration / 2)) - 20.
    lock steering to prograde.
    rcs on.

    wait until time = nodetime2 - (burn_duration / 2).
    lock throttle to 1.

    wait until ship:periapsis = TargetPe - 100.
    lock throttle to 0.
    rcs off.
    print "Succesfully completed orbit transfer to new orbit".
}