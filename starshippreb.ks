clearscreen.
on ag10 {
    aborttest().
}

prep().
fuel().
preburner().
detanking().


function prep {
    ag1 on.
    ag2 on.
    ag3 on.
    print "Welcome to Starship Test Software!".
    print "Running hardware, preparings for software...".
    wait 1.
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    wait 1.
    set goal to "Preburner".
    if goal = "Preburner" {
        set n to 0.03.
    }

    set lenght to 3.
    set fte to ship:partstagged("fte").
    set eng1 to ship:partstagged("VectorS1")[0].
    set eng2 to ship:partstagged("VectorS2")[0].
    set eng3 to ship:partstagged("VectorS3")[0].
    set eng4 to ship:partstagged("VectorVac1")[0].
    set eng5 to ship:partstagged("VectorVac2")[0].
    set eng6 to ship:partstagged("VectorVac3")[0].
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
    if goal = "Preburner" { 
        set tthr to 0.03.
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
    wait until teststatus = "Fueling".
    print "Beginning fueling".
    ag1 off.
    ag2 off.
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    ag3 off.
    toggle ag9.
    wait 0.5.
    print "Fueling finished, press 9".
    wait 1.
    until ag9 {
        printing().
    }

    ag1 on.
    ag2 on.
    ag3 on.
    wait 5.
    set teststatus to goal + " go".
}

function preburner {
    ag4 off.
    wait 2.
    lock throttle to tthr.
    eng1:activate.
    eng2:activate.
    eng3:activate.
    eng4:activate.
    eng5:activate.
    eng6:activate.
    ag4 on.
    print "Test began".
    set n to time:seconds.
    lock t to time:seconds - n.
    until t > lenght - 0.01 {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
        wait 0.1.
    }

    lock throttle to 0.
    wait 1.
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
    print "Test completed".
    set teststatus to "Completed".
}

function detanking {
    print "Test status: " + teststatus.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    ag1 off.
    ag2 off.
    ag6 off.
    ag4 on.
    wait 1.
    toggle ag9.
    print "Detanking".
    until ship:liquidfuel < 200 and ship:oxidizer < 200 {
        printing().
    }
    
    print "Vehicle has been detanked".
    ag1 on.
    ag2 on.
    ag6 on.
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
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
    wait 1.
    unlock throttle.
    detanking().
}