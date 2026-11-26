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

params(120).
until t < 0.0001 {
    d().
}

c().