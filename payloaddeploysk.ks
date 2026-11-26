clearscreen.
lock steering to srfprograde.
wait until vang(ship:facing:vector, ship:velocity:surface)<0.25.
wait 5.
unlock steering.
set ship:control:starboard to 0.3.
set ship:controL:top to 0.3.
wait 1.
set ship:control:top to 0.
wait 1.
set ship:control:starboard to 0.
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

params(960).
until t < 0.0001 {
    d().
}

c().
params(20).
until t < 0.0001 {
    d().
}

c().