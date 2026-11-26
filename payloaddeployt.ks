clearscreen.
lock steering to srfprograde.
wait until vang(ship:facing:vector, ship:velocity:surface)<0.25.
wait 5.
unlock steering.
set ship:control:starboard to 0.2.
set ship:controL:top to 0.1.
wait 1.
set ship:control:starboard to 0.
set ship:control:top to 0.
set now to time:seconds.
set t to time:seconds-now.
until t > 72 {
    clearscreen.
    set t to time:seconds-now.
    print "Time left: " + (72-t) + " Seconds".
    wait 0.1.
}

set times to 7.
until times = 0 {
    params(21).
    until t < 0.0001 {
       d().
    }

    set times to times-1.
    c().
}

set now to time:seconds.
set t to time:seconds-now.
until t > 216 {
    clearscreen.
    set t to time:seconds-now.
    print "Time left: " + (216-t) + " Seconds".
    wait 0.1.
}

lock steering to srfprograde.
wait until vang(ship:facing:vector, ship:velocity:surface)<0.25.
wait 5.
unlock steering.
set ship:control:starboard to 0.2.
set ship:controL:top to 0.1.
wait 1.
set ship:control:starboard to 0.
set ship:control:top to 0.
set times to 7.
until times = 0 {
    params(21).
    until t < 0.0001 {
       d().
    }

    set times to times-1.
    c().
}

set now to time:seconds.
set t to time:seconds-now.
until t > 216 {
    clearscreen.
    set t to time:seconds-now.
    print "Time left: " + (216-t) + " Seconds".
    wait 0.1.
}

lock steering to srfprograde.
wait until vang(ship:facing:vector, ship:velocity:surface)<0.25.
wait 5.
unlock steering.
set ship:control:starboard to 0.2.
set ship:controL:top to 0.1.
wait 1.
set ship:control:starboard to 0.
set ship:control:top to 0.
set times to 7.
until times = 0 {
    params(18).
    until t < 0.0001 {
       d().
    }

    set times to times-1.
    c().
}

function params {
    parameter n.
    set ti to time:seconds + n.
    lock t to ti - time:seconds.
}

function d {
    clearscreen.
    print "Left to deploy: " + t + "seconds".
    wait 0.01.
}

function c {
    stage.
    print "Deploy confirmed!".
}