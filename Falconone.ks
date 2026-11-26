//Settings
clearscreen.
set TargetAp to 150000.
set TargetAp2 to 300000.
set AfterStageSteer to heading(90,40).
set startsteer to heading(90,90).
set PitchKickAngle to heading(90,82).
set PitchKickAlt to 460.
set GravityTurnAlt to 3560.
set rm to 1.
print "Running hardware...".
wait 5.
print "Press 0 for: GO for launch".
wait until ag10.
    //Liftoff
    print "Ready for launch".
    wait 0.
    lock steering to startsteer.
    sas off.
    wait 4.
    stage.
    print "Water Deluge System Activated!".
    wait 2.
    stage.
    lock throttle to 0.01.
    wait 1.
    lock throttle to 1.
    print "Ignition!".
    wait 2.
    stage.
    wait 1.
    stage.
    print "Liftoff!".
    set rm to 2.
    wait 0.

    //Ascent
    wait 0.
    if rm = 2 {
        wait until ship:altitude > PitchKickAlt.
        lock steering to PitchKickAngle.
        print "PitchKick!".

        wait until ship:altitude > GravityTurnAlt.
        lock steering to srfprograde.
        print "Gravity Turn".

        wait until ship:altitude > 8000.
        print "Max-Q".

        wait until stage:liquidfuel < 0.1.
        lock throttle to 0.
        print "MECO".
        rcs on.
        wait 5.
        stage.
        wait 3.
        lock throttle to 0.05.
        stage.
        wait 1.
        lock throttle to 1.
        print "SES-1".
        lock steering to AfterStageSteer.
        wait 5.
        stage.

        wait until ship:altitude > 45000.
        stage.
        print "Fairing Separation Confirmed!".
        set rm to 3.
        wait 0.

        wait until ship:apoapsis > 53000.
        lock steering to prograde.
    }

    //Make Apoapsis
    wait 0.
    if rm = 3 {
      wait until ship:altitude > 60000.
      
      wait until ship:apoapsis >= TargetAp.
      lock throttle to 0.
      print "SECO-1".
      set rm to 4.
      
    }

    //Maneuver Node
    wait 0.
    if rm = 4 {
        set TargetVelocity to (ship:body:mu / (ship:body:radius + TargetAp2))^0.5.
        set nodeTime to eta:apoapsis + time:seconds.
        set nodedv to TargetVelocity - velocityat(ship, nodeTime):orbit:mag.
        set nd to node(nodeTime, 0, 0, nodedv).
        add nd.
        print "Node in:" + round(nd:eta) + ", DeltaV:" + round(nd:deltav:mag).
        set max_acc to ship:maxthrust / ship:mass.
        set burn_duration to nd:deltav:mag / max_acc.
        print "Crude estimated burn duration:" + round(burn_duration) + "s".
        wait until nd:eta <= (burn_duration / 2 + 60).
        set np to nd:deltav.
        lock steering to np.

        wait until vang(np, ship:facing:vector) < 0.25.

        wait until nd:eta <= (burn_duration / 2).

        set tset to 0.
        lock throttle to tset.

        set done to False.
        set dv0 to nd:deltav.
        print "SES-2".
        until done 
        {
            set max_acc to ship:maxthrust / ship:mass.

            set tset to min(nd:deltav:mag / max_acc,1).

            if vdot(dv0, nd:deltav) < 0 
            {
                print "End burn, remain dv" + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
                lock throttle to 0.
                break.
            }

            if nd:deltav:mag < 0.1 
            {
                print "Finalizing burn, remain dv" + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
                wait until vdot(dv0, nd:deltav) < 0.5.
                lock throttle to 0.
                print"SECO-2".
                print "End burn, remain dv" + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
                set done to True.
            }
            
        }

        unlock steering.
        unlock throttle.
        wait 1.
        remove nd.

        //Maneuver Node 2
        switch to 0.
        run ManeuverNode.ks.

        //Payload deploying
        switch to 0.
        run payloaddeploy.ks.
    }