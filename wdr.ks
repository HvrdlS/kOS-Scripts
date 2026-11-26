clearscreen.
on ag10 {
    aborttest().
}

prep().
fuel().
detanking().


function prep {
    ag1 on.
    ag2 on.
    ag3 on.
    print "Welcome to Starship Test Software V3!".
    print "Running hardware, preparings for software...".
    set fte to ship:partstagged("fte").
    wait 1.
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    set goal to "Cryo test".
    print "Goal: " + goal.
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
    ag1 off.
    ag2 off.
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    wait 1.
    until ag9 {
        printing().
    }

    print "Fueling ended, press 9 for detanking and test end".
    set teststatus to "Cryo test".
    toggle ag9.
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to "Detanking".
}

function detanking {
    print "Test status: " + teststatus.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    fte[1]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    ag1 off.
    ag2 off.
    ag3 on.
    wait 1.
    toggle ag9.
    until ship:liquidfuel < 200 and ship:oxidizer < 200 {
        printing().
    }
    
    print "Vehicle has been detanked".
    ag1 on.
    ag2 on.
}

function printing {
    clearscreen.
    print "Time from test beginning: " + testtime + " Seconds".
    print "Test status: " + teststatus.
    print "Goal: " + goal.
    print "Time(KSC): " + time:clock.
    wait 0.1.
}

function aborttest {
    print "Abort".
    lock throttle to 0.
    unlock steering.
    wait 1.
    unlock throttle.
    set teststatus to "Detanking".
    detanking().
}