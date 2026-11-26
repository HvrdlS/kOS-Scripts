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
    set goal to "Static Fire".
    if goal = "Spin Prime" {
        set n to 99.
    } else if goal = "Static fire" {
        set n to 1.
    }

    set topv to ship:facing:topvector.
    set upv to up:vector.
    lock steering to lookdirup(upv,topv).
    set fte to ship:partstagged("fte").
    set bt to ship:partsdubbed("bts")[0].
    set waterdeluge to ship:partstagged("waterdeluge")[0].
    set OLM to ship:partstagged("OLM")[0].
    set tower to ship:partstagged("Tower")[0].
    set rb1 to bt:resources.
    set rb2 to rb1[0].
    set rb3 to rb1[1].
    set lenght to 8.
    set engList to list().
    set i to -1.
    until i >= 32 {
        set i to i + 1.
        engList:add(ship:partstagged("Vector" + i)[0]).
    }

    if goal = "Spin Prime" { 
        set tthr to 0.01.
    } else if goal = "Static fire" {
        set tthr to 1.
    }

    for eng in engList { eng:shutdown. }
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
    ag1 off.
    ag2 off.
    set rb2:enabled to true.
    set rb3:enabled to true.
    Tower:getmodule("ModuleEnginesFX"):doevent("activate engine").
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    set rb2:enabled to false.
    set rb3:enabled to false.
    wait 1.
    ag3 off.
    toggle ag9.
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
    ag3 off.
    waterdeluge:getmodule("ModuleEnginesFX"):doevent("Activate Engine").
    OLM:getmodule("ModuleEnginesFX"):doevent("Activate Engine").
    Tower:getmodule("ModuleEnginesFX"):doevent("Shutdown engine").
    wait 4.
    lock throttle to 0.01.
    print "Test began".
    ship:partstagged("Vector0")[0]:activate.
    ship:partstagged("Vector1")[0]:activate.
    ship:partstagged("Vector2")[0]:activate.
    ship:partstagged("Vector3")[0]:activate.
    ship:partstagged("Vector4")[0]:activate.
    ship:partstagged("Vector5")[0]:activate.
    ship:partstagged("Vector6")[0]:activate.
    ship:partstagged("Vector7")[0]:activate.
    ship:partstagged("Vector8")[0]:activate.
    ship:partstagged("Vector9")[0]:activate.
    ship:partstagged("Vector10")[0]:activate.
    ship:partstagged("Vector11")[0]:activate.
    ship:partstagged("Vector12")[0]:activate.
    wait 1.
    set n to time:seconds.
    lock t to time:seconds-n.
    lock throttle to min(1, 0.01+t).
    until t > 1 {
        printing().
    }

    ship:partstagged("Vector13")[0]:activate.
    ship:partstagged("Vector14")[0]:activate.
    ship:partstagged("Vector16")[0]:activate.
    ship:partstagged("Vector17")[0]:activate.
    ship:partstagged("Vector18")[0]:activate.
    ship:partstagged("Vector20")[0]:activate.
    ship:partstagged("Vector21")[0]:activate.
    ship:partstagged("Vector22")[0]:activate.
    ship:partstagged("Vector24")[0]:activate.
    ship:partstagged("Vector25")[0]:activate.
    ship:partstagged("Vector26")[0]:activate.
    ship:partstagged("Vector28")[0]:activate.
    ship:partstagged("Vector29")[0]:activate.
    ship:partstagged("Vector30")[0]:activate.
    ship:partstagged("Vector32")[0]:activate.
    until t > 2 {
        printing().
    }
    
    ship:partstagged("Vector15")[0]:activate.
    ship:partstagged("Vector19")[0]:activate.
    ship:partstagged("Vector23")[0]:activate.
    ship:partstagged("Vector27")[0]:activate.
    ship:partstagged("Vector31")[0]:activate.
    ag3 on.
    lock throttle to tthr.
    until t > lenght {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
    }

    set n to time:seconds.
    lock t to time:seconds - n.
    lock throttle to max(0.01, tthr-(t/0.4)).
    wait 2.
    print "Test completed".
    lock throttle to 0.
    set teststatus to "Completed, detanking".
}

function detanking {
    print "Test status: " + teststatus.
    set rb2:enabled to true.
    set rb3:enabled to true.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("drain",true).
    Tower:getmodule("ModuleEnginesFX"):doevent("Activate Engine").
    ag3 on.
    ag6 off.
    ag1 off.
    ag2 off.
    wait 1.
    waterdeluge:getmodule("ModuleEnginesFX"):doevent("Shutdown Engine").
    OLM:getmodule("ModuleEnginesFX"):doevent("Shutdown Engine").
    toggle ag9.
    until ship:liquidfuel < 200 and ship:oxidizer < 200 {
        printing().
    }

    print "Vehicle has been detanked".
    for eng in engList { eng:shutdown. }
    Tower:getmodule("ModuleEnginesFX"):doevent("Shutdown Engine").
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
    for eng in engList { eng:shutdown. }
    lock throttle to 0.
    unlock steering.
    wait 1.
    unlock throttle.
    set teststatus to "Detanking".
    detanking().
}