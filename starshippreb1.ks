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
        set n to 0.02.
    }

    set lenght to 3.5.
    set fte to ship:partstagged("fte").
    set engList to list().
    set i to -1.
    until i >= 32 {
        set i to i + 1.
        engList:add(ship:partstagged("Vector" + i)[0]).
    }

    if goal = "Preburner" { 
        set tthr to 0.02.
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
    ag3 off.
    lock throttle to tthr.
    set n to time:seconds.
    lock t to time:seconds-n.
    ship:partstagged("Vector0")[0]:activate.
    ship:partstagged("Vector1")[0]:activate.
    ship:partstagged("Vector2")[0]:activate.
    wait 0.2.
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
    wait 0.8.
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
    wait 1.
    ship:partstagged("Vector15")[0]:activate.
    ship:partstagged("Vector19")[0]:activate.
    ship:partstagged("Vector23")[0]:activate.
    ship:partstagged("Vector27")[0]:activate.
    ship:partstagged("Vector31")[0]:activate.
    ag3 on.
    print "Test began".
    set n to time:seconds.
    lock t to time:seconds - n.
    until t > lenght {
        clearscreen.
        print "Test lenght: " + t + " Seconds".
        wait 0.1.
    }

    lock throttle to max(0.05, tthr-(t/0.8)).
    ship:partstagged("Vector16")[0]:shutdown.
    ship:partstagged("Vector18")[0]:shutdown.
    ship:partstagged("Vector20")[0]:shutdown.
    ship:partstagged("Vector24")[0]:shutdown.
    ship:partstagged("Vector26")[0]:shutdown.
    ship:partstagged("Vector28")[0]:shutdown.
    ship:partstagged("Vector32")[0]:shutdown.
    wait 0.5.
    ship:partstagged("Vector14")[0]:shutdown.
    ship:partstagged("Vector22")[0]:shutdown.
    ship:partstagged("Vector30")[0]:shutdown.
    wait 0.3.
    ship:partstagged("Vector13")[0]:shutdown.
    ship:partstagged("Vector17")[0]:shutdown.
    ship:partstagged("Vector21")[0]:shutdown.
    ship:partstagged("Vector25")[0]:shutdown.
    ship:partstagged("Vector29")[0]:shutdown.
    wait 0.4.
    ship:partstagged("Vector15")[0]:shutdown.
    ship:partstagged("Vector19")[0]:shutdown.
    ship:partstagged("Vector23")[0]:shutdown.
    ship:partstagged("Vector27")[0]:shutdown.
    ship:partstagged("Vector31")[0]:shutdown.
    wait 0.4.
    ship:partstagged("Vector4")[0]:shutdown.
    ship:partstagged("Vector6")[0]:shutdown.
    ship:partstagged("Vector8")[0]:shutdown.
    ship:partstagged("Vector10")[0]:shutdown.
    ship:partstagged("Vector12")[0]:shutdown.
    wait 0.2.
    ship:partstagged("Vector3")[0]:shutdown.
    ship:partstagged("Vector5")[0]:shutdown.
    ship:partstagged("Vector7")[0]:shutdown.
    ship:partstagged("Vector9")[0]:shutdown.
    ship:partstagged("Vector11")[0]:shutdown.
    wait 0.2.
    ship:partstagged("Vector0")[0]:shutdown.
    ship:partstagged("Vector1")[0]:shutdown.
    ship:partstagged("Vector2")[0]:shutdown.
    print "Test completed".
    set teststatus to "Completed".
}

function detanking {
    print "Test status: " + teststatus.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    fte[1]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    ag1 off.
    ag2 off.
    ag6 off.
    ag3 on.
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
    for eng in engList {
        eng:shutdown.
    }
    wait 1.
    unlock throttle.
    detanking().
}