clearscreen.
on ag10 {
    aborttest().
}

prep().
fuel().
preburner().
detanking().


function prep {
    print "Welcome to Starship Test Software V2!".
    wait 2.
    print "Running hardware, preparings for software...".
    wait 5.
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    stage.
    wait 1.
    set goal to "Preburner".
    if goal = "Preburner" {
        set n to 0.1.
    }

    set lenght to 2.
    set maxthr to ship:maxthrust.
    set needthr to maxthr*n.
    set eng to ship:partstagged("Vector1")[0].
    eng:activate.
    if goal = "Preburner" { 
        set tthr to 0.1.
    }

    print "Goal: " + goal.
    print "Lenght: " + lenght + " Seconds".
    print "Need throttle on test: " + needthr + "kn".
    print "Press 9".
    wait 1.
    wait until ag9.
    set now to time:seconds.
    lock testtime to time:seconds - now.
    wait 1.
    toggle ag9.
    set teststatus to "Fueling".
    print "Go for test".
}

function fuel {
    wait until teststatus = "Fueling".
    print "Beginning fueling".
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    toggle ag3.
    toggle ag2.
    toggle ag1.
    toggle ag9.
    wait 0.5.
    print "Fueling finished, press 9".
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to goal + " go".
}

function preburner {
    lock curthr to eng:thrust.
    lock diff to needthr - curthr.
    wait 1.
    lock throttle to tthr.
    print "Test began".
    set n to time:seconds.
    lock t to time:seconds - n.
    until t > lenght - 0.01 {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
        print "Need throttle: " + needthr + "kn".
        print "Current throttle: " + curthr + "kn".
        print "Maximum throttle: " + maxthr + "kn".
        print "Difference: " + diff + "kn".
        log t + ";" + diff + ";" + maxthr + ";" to starhoppertest.txt.
        wait 0.1.
    }

    set throttle to 0.
    wait 1.
    eng:shutdown.
    print "Test completed".
    set teststatus to "Completed".
}

function detanking {
    wait until teststatus = "Completed".
    print "Test status: " + teststatus.
    ag3 off.
    ag2 off.
    ag1 on.
    wait 1.
    toggle ag9.
    print "Detanking".
    wait 300.
    toggle ag1.
}

function printing {
    clearscreen.
    print "Time from test beginning: " + testtime + " Seconds".
    print "Test status: " + teststatus.
    print "Goal: " + goal.
    print "Lenght of test: " + lenght + " Seconds".
    print "Time(KSC): " + time:clock.
    wait 0.1.
}

function aborttest {
    print "Abort".
    lock throttle to 0.
    unlock steering.
    eng:shutdown.
    wait 1.
    unlock throttle.
    detanking().
}