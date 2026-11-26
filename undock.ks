@clobberbuiltins off.
clearscreen.
set missionstatus to "Undocking preparation".
ag9 off.
set steeringManager:maxstoppingtime to 0.05.
set MyPort to ship:partsdubbed("MyPort")[0].
set T to vessel("ISS").
set TargetPort to T:partsdubbed("TargetPort")[0].
print "Press 9 to undock".
until ag9 {
    clearscreen.
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
    wait 0.1.
}

undock().
depart().
run deorbitcd.

function undock {
    set missionstatus to "Undock".
    print "T-" + 5 + " Seconds".
    wait 1.
    print "T-" + 4 + " Seconds".
    wait 1.
    print "T-" + 3 + " Seconds".
    wait 1.
    print "T-" + 2 + " Seconds".
    wait 1.
    print "T-" + 1 + " Second".
    wait 1.
    MyPort:undock.
    if ship:mass <=10000 {
        set missionstatus to "Undocked".
    } else {
        TargetPort:undock.
    }

    if missionstatus = "Undocked" {
        wait 0.1.
        print "Undocking confirmed, burn 0".
        rcs on.
        lock TargetVector to TargetPort:position-MyPort:position.
        lock steering to TargetVector.
        lock RelativeVelocity to T:velocity:orbit - ship:velocity:orbit.
        wait 1.
        set ship:control:fore to -0.1.
        set ship:control:top to 0.1.
        wait 0.01.
        wait 1.
        set ship:control:fore to -0.1.
        set ship:control:top to 0.1.
        wait 0.01.
        set steer to ship:facing:vector.
        lock steering to steer.
        until RelativeVelocity:mag > 0.5 {
            printing().
        }

        set ship:control:fore to 0.
        set ship:control:top to 0.
        print "Burn 0 completed".
        wait 2.
        set missionstatus to "Burn 1".
    }
}


function depart {
    until TargetVector:mag>150 {
        printing().
    }

    set missionstatus to "Burn 1 execution".
    print "Ship is 150m from station, executing burn 1".
    wait 2.
    set ship:controL:fore to -0.5.
    until RelativeVelocity:mag > 1 {
        printing().
    }
    
    set ship:controL:fore to 0.
    set missionstatus to "Burn 1 completed, orienting retrograde".
    print "Burn 1 completed".
    wait 2.
    lock steering to retrograde.
    until vang(ship:facing:vector, -ship:velocity:orbit)<0.5 {
        printing().
    }

    print "Ship is oriented retrograde, awaiting for 1000m distance for burn 2".
    wait 2.
    until TargetVector:mag>1000 {
        printing().
    }

    set ship:control:fore to 1.
    set accvec to ship:sensors:acc - ship:sensors:grav.
    set accel to accvec:mag.
    set missionstatus to "Burn 2 execution till 185km periapsis, checking acceleration for draco thrusters for burn 3".
    until ship:periapsis < 180000 { 
       print "Acceleration is " + accel + "M/S^2".
       wait 0.1.
       printing().
    }

    set ship:control:fore to 0.
    set missionstatus to "Burn 2 completed, waiting till eta periapsis 2 minutes for circularization burn 3, steering unlocked".
    lock TargetVector to T:position-ship:position.
    unlock steering.
    print "Burn two completed".
    wait 2.
    until eta:periapsis < 120 {
        printing().
    }

    set missionstatus to "Burn 3 preparing".
    set TargetAp to 125000 + body:radius.
    set Apo to ship:periapsis + body:radius.
    set smja to (Apo + TargetAp) / 2.
    set targetvel to sqrt(body:mu*((2/Apo)-(1/smja))).
    set maneuvertime to eta:periapsis + time:seconds.
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    set needvel to targetvel - apvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
    burn_exec().
    set missionstatus to "Burn 3 completed, awaiting for burn 4 position in half orbit".
    set maneuvertime to orbit:period / 2 + time:seconds.
    set TargetAp to 80000 + body:radius.
    set Apo to (positionat(ship, maneuvertime)-body:position):mag.
    set smja to (Apo + TargetAp) / 2.
    set targetvel to sqrt(body:mu*((2/Apo)-(1/smja))).
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    set needvel to targetvel - apvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
    burn_exec().
    set missionstatus to "Burn 4 completed, ready for trunk separation and final burn".
    print missionstatus.
    wait 5.
}


function abortofscript {
    clearscreen.
    print "Program aborted".
    wait 2.
    print 3/0.
}


function printing {
    clearscreen.
    print "Mission status: " + missionstatus.
    print "Approach Velocity: " + vdot(RelativeVelocity,TargetVector:normalized).
    print "Target Distance: " + TargetVector:mag.
    print "Press 10 to abort current program".
    wait 0.1.
}


function burn_exec {
    set max_acc to accel.
    set burn_duration to nd:deltav:mag/max_acc.
    print "Burn duration: " + burn_duration + "s".
    lock steering to prograde.
    wait 5.
    until nd:eta <= (burn_duration / 2 + 60) {
        printing().
    }
    
    set np to nd:deltav.
    lock steering to np.
    until vang(np, ship:facing:vector) < 0.5 {
        printing().
    }

    print("Vehicle is aligned with node").
    wait 4.
    until nd:eta <= (burn_duration / 2) {
        printing().
    }

    set ship:control:fore to 0.
    set done to False.
    set dv0 to nd:deltav.
    until done
    {
        set max_acc to accel.
        set ship:control:fore to min(nd:deltav:mag+0.1 / max_acc, 1).
        if vdot(dv0, nd:deltav) < 0
        {
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            set ship:control:fore to 0.
            break.
        }

        if nd:deltav:mag < 0.1
        {
            print "Finishing burn, dv " + nd:deltav:mag + "m/s".
            wait until vdot(dv0, nd:deltav) < 0.5.
            set ship:control:fore to 0.
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            set done to True.
        }
    }

    unlock steering.
    unlock throttle.
    remove nd.
}