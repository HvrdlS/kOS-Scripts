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
    set goal to "Static fire".
    if goal = "Preburner" {
        set n to 95.
    } else if goal = "Static fire" {
        set n to 1.
    }

    set northPole TO latlng(90,0).
    set head TO mod(360 - northPole:bearing,360).
    lock steering to heading(180,90).
    set lenght to 4.5.
    set eng to ship:partstagged("Vector1")[0].
    eng:activate.
    if goal = "Preburner" { 
        set tthr to 0.05.
    } else if goal = "Static fire" {
        set tthr to 1.
    }

    print "Goal: " + goal.
    print "Lenght: " + lenght + " Seconds".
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
    print "Beginning fueling".
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    set maxthr to ship:maxthrust.
    set needthr to maxthr/n.
    wait 1.
    ag2 on.
    ag3 on.
    ag1 on.
    wait 1.
    toggle ag9.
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
    lock throttle to 0.1.
    wait 1.
    set n to time:seconds.
    lock t to time:seconds - n.
    lock throttle to min(tthr, t/0.3).
    print "Test began".
    until t > lenght - 0.0000001 {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
        print "Need throttle: " + needthr + "kn".
        print "Current throttle: " + curthr + "kn".
        print "Maximum throttle: " + maxthr + "kn".
        print "Difference: " + diff + "kn".
        log t + ";" + diff + ";" + maxthr + ";" + needthr + ";" + curthr + ";" to starhoppertest.txt.
        wait 0.01.
    }

    lock throttle to 0.1.
    print "Test completed".
    wait 4.
    lock throttle to 0.
    set teststatus to "Completed, detanking".
}

function detanking {
    print "Test status: " + teststatus.
    ag2 off.
    ag3 off.
    ag1 on.
    eng:shutdown.
    wait 1.
    toggle ag9.
    wait 400.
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
    eng:shutdown.
    lock throttle to 0.
    unlock steering.
    wait 1.
    unlock throttle.
    set teststatus to "Detanking".
    detanking().
}