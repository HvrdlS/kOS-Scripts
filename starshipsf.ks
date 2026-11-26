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
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    set goal to "Spin Prime".
    if goal = "Spin Prime" {
        set n to 99.
    } else if goal = "Static fire" {
        set n to 1.
    }

    set sroll to ship:facing:roll.
    set lenght to 5.
    set fte to ship:partstagged("fte").
    set eng1 to ship:partstagged("VectorS1")[0].
    set eng2 to ship:partstagged("VectorS2")[0].
    set eng3 to ship:partstagged("VectorS3")[0].
    set eng4 to ship:partstagged("VectorVac1")[0].
    set eng5 to ship:partstagged("VectorVac2")[0].
    set eng6 to ship:partstagged("VectorVac3")[0].
    set hts to ship:partsnamed("externalTankRound").
    set r1 to hts[0].
    set r2 to hts[1].
    set r3 to r1:resources.
    set r4 to r2:resources.
    set r5 to r3[0].
    set r6 to r3[1].
    set r7 to r4[0].
    set r8 to r4[1].
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
    set sas to true.
    wait 0.01.
    set sasmode to "radialout".
    if goal = "Spin Prime" { 
        set tthr to 0.01.
    } else if goal = "Static fire" {
        lock tthr to twr()*0.9.
    }

    print "Goal: " + goal.
    print "Lenght: " + lenght + " Seconds".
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
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    set r5:enabled to false.
    set r6:enabled to false.
    set r7:enabled to false.
    set r8:enabled to false.
    ag4 off.
    toggle ag9.
    print "Fueling finished, press 9".
    until ag9 {
        printing().
    }

    ag1 on.
    ag2 on.
    ag4 on.
    wait 5.
    set teststatus to goal + " go".
}

function preburner {
    ag4 off.
    wait 2.
    eng4:activate.
    eng5:activate.
    eng6:activate.
    print "Test began".
    lock throttle to 0.01.
    wait 1.
    set n to time:seconds.
    lock t to time:seconds - n.
    lock throttle to min(tthr, 0.01+(t/0.4)).
    until t > 1 {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
        wait 0.01.
    }

    eng1:activate.
    eng2:activate.
    eng3:activate.
    ag4 on.
    until t > lenght {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
        wait 0.01.
    }

    set n to time:seconds.
    lock t to time:seconds - n.
    lock throttle to max(0.01, tthr-(t/0.4)).
    wait 1.
    print "Test completed".
    lock throttle to 0.
    set teststatus to "Completed, detanking".
}

function detanking {
    print "Test status: " + teststatus.
    set r5:enabled to true.
    set r6:enabled to true.
    set r7:enabled to true.
    set r8:enabled to true.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("drain",true).
    fte[1]:getmodule("ModuleResourceDrain"):doaction("drain",true).
    ag4 on.
    ag6 off.
    ag1 off.
    ag2 off.
    wait 1.
    toggle ag9.
    until ship:liquidfuel < 200 and ship:oxidizer < 200 {
        printing().
    }

    print "Vehicle has been detanked".
    set sas to false.
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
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
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
    lock throttle to 0.
    unlock steering.
    unlock throttle.
    set teststatus to "Detanking".
    detanking().
}

function twr {
    set g to body:mu / body:radius^2.
    if ship:availablethrust > 0 {
        return ship:mass * g / ship:availablethrust.
    }  else if ship:availablethrust = 0 {
        return 0.
    }
}