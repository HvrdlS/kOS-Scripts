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

params(150).
until t < 0.0001 {
    d().
}

c().

params(50).
until t < 0.0001 {
    d().
}

c().

params(40).
until t < 0.0001 {
    d().
}

c().

params(65).
until t < 0.0001 {
    d().
}

c().

params(80).
until t < 0.0001 {
    d().
}

c().

params(60).
until t < 0.0001 {
    d().
}

c().

params(40).
until t < 0.0001 {
    d().
}

c().

params(50).
until t < 0.0001 {
    d().
}

c().

params(65).
until t < 0.0001 {
    d().
}

c().

params(60).
until t < 0.0001 {
    d().
}

c().