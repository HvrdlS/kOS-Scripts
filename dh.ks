main().

function main {
    preflight().
    ascent().
    hover().
    landing().
}

function preflight {
    set padaltitude to alt:radar.
    lock altit to alt:radar - padaltitude.
    set targetalt to 0.5.
    lock g to constant:g * body:mass / body:radius^2.
    lock twr to g * ship:mass / ship:availablethrust.
    set steer to heading(90,90).
}

function ascent {
    print "Press 0 for launch".
    wait until ag10.
    print padaltitude.
    rcs on.
    lock throttle to twr * 1.05.
    lock steering to steer.

    wait until altit > targetalt - 0.05.
    lock throttle to twr * 0.95.
}

function hover {
    wait until ship:verticalspeed < 0.01.
    print altit.
    lock throttle to 1.048 * twr.
    print "We`re hovering!".
    wait 5.
}

function landing {
    lock throttle to 0.
    wait until ship:status = "Landed".
    unlock steering.
    unlock throttle.
    print "We`ve landed!".
    set ship:control:neutralize to true.
}