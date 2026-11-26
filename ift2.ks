clearscreen.
on ag10 {
    abortflight().
}

prep().
fuel().
flight().
detanking().


function prep {
    ag1 on.
    ag2 on.
    ag3 on.
    ag4 on.
    ag6 on.
    print "Welcome to Starship Flight Software".
    print "Running hardware, preparings for software...".
    wait 1.
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    wait 1.
    set goal to "Launch".
    lock g to constant:g * body:mass / body:radius^2.
    lock twr to ship:mass * g / ship:availablethrust.
    lock steering to heading(52,90).
    set targetAp1 to 117000.
    set targetPe to 75000.
    set targetAp to 20000.
    set Azimuth to 115.
    set PitchKickAlt to 500.
    set ring to ship:partstagged("ring")[0].
    set fte to ship:partstagged("fte").
    set bt to ship:partstagged("bts")[0].
    set rb1 to bt:resources.
    set rb2 to rb1[0].
    set rb3 to rb1[1].
    set rb2:enabled to true.
    set rb3:enabled to true.
    set hts to ship:partsnamed("externalTankRound").
    set r1 to hts[0].
    set r2 to hts[1].
    set r3 to r1:resources.
    set r4 to r2:resources.
    set r5 to r3[0].
    set r6 to r3[1].
    set r7 to r4[0].
    set r8 to r4[1].
    set r5:enabled to true.
    set r6:enabled to true.
    set r7:enabled to true.
    set r8:enabled to true.
    set h to alt:radar.
    lock altit to alt:radar-h.
    set hingelist to ship:partsnamed("hinge.01").
    hingelist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    hingelist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    hingelist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    hingelist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    set eng1 to ship:partstagged("VectorS1")[0].
    set eng2 to ship:partstagged("VectorS2")[0].
    set eng3 to ship:partstagged("VectorS3")[0].
    set eng4 to ship:partstagged("VectorVac1")[0].
    set eng5 to ship:partstagged("VectorVac2")[0].
    set eng6 to ship:partstagged("VectorVac3")[0].
    set engList to list().
    set i to -1.
    until i >= 32 {
        set i to i + 1.
        engList:add(ship:partstagged("Vector" + i)[0]).
    }

    for eng in engList { eng:shutdown. }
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
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    ag1 off.
    ag2 off.
    wait 1.
    until ag9 {
        printing().
    }

    set rb2:enabled to false.
    set rb3:enabled to false.
    set r5:enabled to false.
    set r6:enabled to false.
    set r7:enabled to false.
    set r8:enabled to false.
    set teststatus to goal + " preparing".
    wait 1.
    ag3 off.
    print "Fueling finished, press 9".
    wait 1.
    until ag9 {
        printing().
    }

    toggle ag9.
    set teststatus to goal + " go".
}

function flight {
    print "Hold for final GO/NO GO, press 9".
    set teststatus to goal + "GO/NO GO POLL".
    until ag9 {
        printing().
    }

    toggle ag9.
    ag1 on.
    ag2 on.
    ag3 on.
    set teststatus to goal.
    print "Countdown initiated, T-10".
    set now to time:seconds.
    lock t to time:seconds-now.
    until t >= 8 {
        clearscreen.
        print "T-" + (10-t).
        wait 1.
    }

    ag3 off.
    lock throttle to 0.05.
    set n to time:seconds.
    lock t to time:seconds-n.
    ship:partstagged("Vector0")[0]:activate.
    ship:partstagged("Vector1")[0]:activate.
    ship:partstagged("Vector2")[0]:activate.
    lock throttle to min(0.55, t/1).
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
    print "T-" + 1.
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
    print "T-" + 0.
    ship:partstagged("Vector15")[0]:activate.
    ship:partstagged("Vector19")[0]:activate.
    ship:partstagged("Vector23")[0]:activate.
    ship:partstagged("Vector27")[0]:activate.
    ship:partstagged("Vector31")[0]:activate.
    set now to time:seconds.
    lock testtime to time:seconds - now.
    print "Full Ignition".
    ag3 on.
    until testtime > 2 {
        printing().      
    }

    set n to time:seconds.
    lock t to time:seconds-n.
    lock throttle to min(0.95, 0.55+t/1).
    until ship:verticalspeed > 0.3 {
        printing().
    }

    set teststatus to goal.
    print "Liftoff".
    lock steering to heading(52,86).
    until altit > pitchkickalt-200 {
        printing().
    }

    lock steering to heading(Azimuth, 90, 90).
    until altit > pitchkickalt {
        printing().
    }

    set gravityturn to 90-((((ship:apoapsis/TargetAp1)^0.85))*90).
    lock steering to heading(Azimuth, gravityturn, 90).
    until altit > 2500 {
        set gravityturn to 90-(((ship:apoapsis/TargetAp1)^0.85)*90).
        printing().
    }

    lock throttle to twr*1.52.
    set oldq to ship:q.
    wait 0.1.
    set newq to ship:q.
    until newq < oldq {
        printing().
        set gravityturn to 90-(((ship:apoapsis/TargetAp1)^0.85)*90).
        set oldq to ship:q.
        wait 0.1.
        set newq to ship:q.
    }
    
    print "Max-Q".
    wait 2.
    until altit > 9000 {
        set gravityturn to 90-(((ship:apoapsis/TargetAp1)^0.85)*90).
        printing().
    }

    lock throttle to twr*2.3.
    until altit > 25000 {
        set gravityturn to 90-(((ship:apoapsis/TargetAp1)^0.85)*90).
        printing().
    }

    ag4 off.
    lock throttle to twr*1.75.
    until altit > 33200 {
        set gravityturn to 90-(((ship:apoapsis/TargetAp1)^0.85)*90).
        printing().
    }

    set thrott to throttle.
    set n to time:seconds.
    lock t to time:seconds-now.
    lock throttle to max(0.2, max(thrott,(1.8-t)/2)).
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
    lock throttle to 1.
    wait 0.2.
    set ship:partstagged("Vector0")[0]:thrustlimit to 50.
    set ship:partstagged("Vector1")[0]:thrustlimit to 50.
    set ship:partstagged("Vector2")[0]:thrustlimit to 50.
    wait 4.
    set eng4:thrustlimit to 5.
    set eng5:thrustlimit to 5.
    set eng6:thrustlimit to 5.
    eng4:activate.
    eng5:activate.
    eng6:activate.
    wait 0.5.
    set eng1:thrustlimit to 50.
    set eng2:thrustlimit to 50.
    set eng3:thrustlimit to 50.
    eng1:activate.
    eng2:activate.
    eng3:activate.
    set n to time:seconds.
    set t to time:seconds - n.
    lock vacthr to min(1, t/1).
    rcs on.
    until t > 1 {
        set eng4:thrustlimit to vacthr.
        set eng5:thrustlimit to vacthr.
        set eng6:thrustlimit to vacthr.
        set t to time:seconds - n.
    }

    wait 0.5.
    ring:getmodule("ModuleDecouple"):doevent("Отделить").
    set gravityturn to 90-(((ship:apoapsis/TargetPe)^0.8)*90).
    set eng1:thrustlimit to 100.
    set eng2:thrustlimit to 100.
    set eng3:thrustlimit to 100.
    set eng4:thrustlimit to 100.
    set eng5:thrustlimit to 100.
    set eng6:thrustlimit to 100.
    set n to time:seconds.
    lock t to time:seconds - n.
    until t > 30 {
        set gravityturn to max(0, 90-(((ship:apoapsis/TargetPe)^0.8)*90)).
        printing().
    }

    lock throttle to 0.5.
    until ship:periapsis > -300000 {
        set gravityturn to max(0, 90-(((ship:apoapsis/100000)^0.7)*90)).
        printing().
    }

    fte[0]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    until ship:periapsis > TargetPe {
        set gravityturn to max(0, 90-(((ship:apoapsis/100000)^0.7)*90)).
        printing().
    }

    lock throttle to 0.
}

function detanking {
    print "Test status: " + teststatus.
    fte[0]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    fte[1]:getmodule("ModuleResourceDrain"):doaction("слить",true).
    ag3 on.
    ag1 off.
    ag2 off.
    for eng in engList { eng:shutdown. }
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    eng4:shutdown.
    eng5:shutdown.
    eng6:shutdown.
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

function abortflight {
    print "Abort".
    if teststatus = goal {
        ag7 on.
        ag8 on.
    } else if teststatus = goal and ship:verticalspeed < 0.1 {
        set n to time:seconds.
        lock t to time:seconds - n.
        set thr to throttle.
        lock throttle to max(0, thr-(t/2*thr)).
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
        lock throttle to 0.
        set teststatus to "Detanking".
        detanking().
    } else {
      for eng in engList { eng:shutdown. }
      lock throttle to 0. 
      unlock steering.
      wait 1.
      unlock throttle.
      set teststatus to "Detanking".
      detanking().
    }
}