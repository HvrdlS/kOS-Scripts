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
    ag4 on.
    print "Welcome to Starship Test Software!".
    print "Running hardware, preparings for software...".
    set fte to ship:partstagged("fte").
    set hts to ship:partsnamed("externalTankRound").
    set r1 to hts[0].
    set r2 to hts[1].
    set r3 to r1:resources.
    set r4 to r2:resources.
    set r5 to r3[0].
    set r6 to r3[1].
    set r7 to r4[0].
    set r8 to r4[1].
    set topv to ship:facing:topvector.
    set upv to up:vector.
    lock steering to lookdirup(upv,topv).
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    set goal to "Cryo test".
    print "Goal: " + goal.
    print "Press 9".
    wait until ag9.
    set now to time:seconds.
    lock testtime to time:seconds - now.
    toggle ag9.
    set teststatus to "Fueling".
    print "Go for test".
}

function fuel {
    print "Beginning fueling".
    ag1 off.
    ag2 off.
    set r5:enabled to true.
    set r6:enabled to true.
    set r7:enabled to true.
    set r8:enabled to true.
    print "Awaiting for fueling end, press 9 to end".
    until ag9 {
        printing().
    }

    print "Fueling ended, press 9 for detanking and test end".
    set r5:enabled to false.
    set r6:enabled to false.
    set r7:enabled to false.
    set r8:enabled to false.
    set teststatus to "Cryo test".
    toggle ag9.
    until ag9 {
        printing().
    }

    set teststatus to "Detanking".
}

function detanking {
    print "Test status: " + teststatus.
    set r5:enabled to true.
    set r6:enabled to true.
    set r7:enabled to true.
    set r8:enabled to true.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("drain",true).
    fte[0]:getmodule("ModuleResourceDrain"):doaction("drain",true).
    ag1 off.
    ag2 off.
    ag4 on.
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